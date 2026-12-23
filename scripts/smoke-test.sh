#!/usr/bin/env bash
# End-to-end check of both backends against a real database.
#
# Expects the REST API on $API_URL and the admin GraphQL API on $GRAPHQL_URL,
# both connected to a database loaded from database/*.sql. CI runs this; you
# can also run it locally after `npm run db:up` and `npm run dev`.
set -euo pipefail

API_URL=${API_URL:-http://localhost:5000}
GRAPHQL_URL=${GRAPHQL_URL:-http://localhost:4000/graphql}
STAMP=$(date +%s)

pass=0
check() {  # check <description> <command...>
    local description=$1
    shift
    if "$@"; then
        pass=$((pass + 1))
        echo "ok   - $description"
    else
        echo "FAIL - $description"
        exit 1
    fi
}

# curl wrapper: prints "<status> <body>"
call() {
    local method=$1 url=$2 body=${3:-} token=${4:-}
    local args=(-s -o /tmp/smoke-body -w '%{http_code}' -X "$method" "$url" -H 'Content-Type: application/json')
    [ -n "$token" ] && args+=(-H "Authorization: Bearer $token")
    [ -n "$body" ] && args+=(-d "$body")
    local status
    status=$(curl "${args[@]}")
    echo "$status $(cat /tmp/smoke-body)"
}
status_of() { echo "${1%% *}"; }
body_of()   { echo "${1#* }"; }

gql() {  # gql <query> [token]
    local payload
    payload=$(jq -n --arg q "$1" '{query: $q}')
    call POST "$GRAPHQL_URL" "$payload" "${2:-}"
}

# ------------------------------------------------------------ REST API
r=$(call GET "$API_URL/health")
check "health check" test "$(status_of "$r")" = 200

r=$(call GET "$API_URL/api/courses")
check "lists the active seeded courses" test "$(body_of "$r" | jq '[.. | objects | select(has("code"))] | length')" -ge 4

signup=$(jq -n --arg u "tutor$STAMP" '{firstName:"Test", lastName:"Tutor", username:$u, email:($u+"@example.com"), password:"Passw0rd!", role:"tutor"}')
r=$(call POST "$API_URL/api/auth/signup" "$signup")
check "sign up a tutor" test "$(status_of "$r")" = 201
user_id=$(body_of "$r" | jq -r '.user.id')

r=$(call POST "$API_URL/api/auth/signup" "$signup")
check "duplicate sign-up is rejected" test "$(status_of "$r")" = 400

r=$(call POST "$API_URL/api/auth/signin" "$(jq -n --arg e "tutor$STAMP@example.com" '{email:$e, password:"wrong"}')")
check "wrong password is rejected" test "$(status_of "$r")" = 401

r=$(call POST "$API_URL/api/auth/signin" "$(jq -n --arg e "tutor$STAMP@example.com" '{email:$e, password:"Passw0rd!"}')")
check "sign in" test "$(status_of "$r")" = 200
token=$(body_of "$r" | jq -r '.token')

r=$(call GET "$API_URL/api/auth/me" "" "$token")
check "profile with token" test "$(body_of "$r" | jq -r '.. | .username? // empty' | head -1)" = "tutor$STAMP"

r=$(call GET "$API_URL/api/auth/me")
check "profile without token is refused" test "$(status_of "$r")" -ge 400

application='{"availability":"part-time","courseCode":"CS101","role":"tutor","experience":2,
  "phoneNumber":"0400000000","emergencyContact":"Sam","emergencyPhone":"0400000001","preferredHours":"10",
  "previousInstitutions":"City College","teachingAreas":"Python","motivation":"I enjoy teaching","references":"Dr Smith"}'
r=$(call POST "$API_URL/api/applications/submit" "$application" "$token")
check "submit an application" test "$(status_of "$r")" = 201

r=$(call POST "$API_URL/api/applications/submit" "$application" "$token")
check "second application for the same course is rejected" test "$(status_of "$r")" = 400

r=$(call GET "$API_URL/api/applications/user" "" "$token")
check "tutor sees their application" test "$(body_of "$r" | jq '.applications | length')" = 1

# ------------------------------------------------------ Admin GraphQL API
r=$(gql 'mutation { login(username: "admin", password: "wrong") { token } }')
check "admin login with a wrong password fails" test "$(body_of "$r" | jq '.errors | length')" -ge 1

r=$(gql 'mutation { login(username: "admin", password: "admin") { token } }')
admin_token=$(body_of "$r" | jq -r '.data.login.token')
check "admin login" test -n "$admin_token" -a "$admin_token" != null

r=$(gql '{ users { id username isBlocked } }')
check "admin queries need a token" test "$(body_of "$r" | jq '.errors | length')" -ge 1

r=$(gql '{ users { id username isBlocked } }' "$admin_token")
check "admin lists users" test "$(body_of "$r" | jq --arg u "tutor$STAMP" '[.data.users[] | select(.username == $u)] | length')" = 1

r=$(gql '{ courses { code isActive } }' "$admin_token")
check "admin lists courses" test "$(body_of "$r" | jq '.data.courses | length')" -ge 5

r=$(gql "mutation { createCourse(input: {code: \"TEST$STAMP\", name: \"Smoke Test\"}) { id code } }" "$admin_token")
course_id=$(body_of "$r" | jq -r '.data.createCourse.id')
check "admin creates a course" test -n "$course_id" -a "$course_id" != null

lecturer=$(jq -n --arg u "lect$STAMP" '{firstName:"Test", lastName:"Lecturer", username:$u, email:($u+"@example.com"), password:"Passw0rd!", role:"lecturer"}')
lecturer_id=$(body_of "$(call POST "$API_URL/api/auth/signup" "$lecturer")" | jq -r '.user.id')
r=$(gql "mutation { assignLecturerToCourse(courseId: \"$course_id\", lecturerId: \"$lecturer_id\", semester: \"1\", year: 2025) { id } }" "$admin_token")
check "admin assigns a lecturer to the course" test "$(body_of "$r" | jq -r '.data.assignLecturerToCourse.id')" != null

r=$(gql '{ applications { id courseCode transport status user { username } } unchosenCandidatesReport { id } courseReports { course { code } totalApplicants } }' "$admin_token")
check "admin reports run" test "$(body_of "$r" | jq '.errors // [] | length')" = 0

r=$(gql "mutation { blockUser(id: \"$user_id\") { isBlocked } }" "$admin_token")
check "admin blocks the tutor" test "$(body_of "$r" | jq -r '.data.blockUser.isBlocked')" = true

r=$(call POST "$API_URL/api/auth/signin" "$(jq -n --arg e "tutor$STAMP@example.com" '{email:$e, password:"Passw0rd!"}')")
check "blocked tutor can't sign in" test "$(status_of "$r")" = 403

r=$(gql "mutation { unblockUser(id: \"$user_id\") { isBlocked } }" "$admin_token")
check "admin unblocks the tutor" test "$(body_of "$r" | jq -r '.data.unblockUser.isBlocked')" = false

r=$(gql "mutation { deleteCourse(id: \"$course_id\") }" "$admin_token")
check "admin deletes the course" test "$(body_of "$r" | jq -r '.data.deleteCourse')" = true

echo "$pass checks passed"
