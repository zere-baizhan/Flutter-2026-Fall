# docs/

## Needed for the week-12 checkpoint
Postman screenshots of both APIs (plus auth):

- [ ] `postman_openfda_search.png`: `GET https://api.fda.gov/drug/label.json?search=openfda.brand_name:"tylenol"&limit=20&skip=0` → 200, `meta.results.total` visible
- [ ] `postman_openfda_no_match.png`: same with `"zzzqqq"` → **404** (search maps this to an empty list)
- [ ] `postman_mockapi_tasks_get.png`: `GET https://<project>.mockapi.io/api/v1/tasks` → 200
- [ ] `postman_mockapi_tasks_post.png`: `POST .../tasks` with a JSON body → 201
- [ ] `postman_dummyjson_login.png`: `POST https://dummyjson.com/auth/login` `{"username":"emilys","password":"emilyspass"}` → `accessToken`
- [ ] `postman_dummyjson_me_401.png`: `GET https://dummyjson.com/auth/me` with no token → **401**

## Later
- [ ] `decisions.md`: 10–15 one-line decisions, each with owner + rejected alternative
- [ ] `mockoon.json`: fallback copy of the `tasks` resource
- [ ] `screenshot_about_release.png`: About screen of the release APK on a real phone
- [ ] Two-minute screen recording of the main flow
