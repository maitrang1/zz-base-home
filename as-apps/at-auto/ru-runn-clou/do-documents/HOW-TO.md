# How to use ru-runn-clou

## Put it on Render
1. Open https://dashboard.render.com and click **New** → **Web Service**.
2. Pick **GitLab** and choose the repo `zz-base-home`.
3. Set **Language** to **Docker**.
4. Set **Root Directory** to `as-apps/at-auto/ru-runn-clou`.
5. Set **Instance Type** to **Free**.
6. Under **Environment**, add `RUNN_TOKEN` and paste your secret (32+ characters).
7. Click **Create Web Service**. The first build takes a few minutes.
8. Open `https://<your-service>.onrender.com/ping`. It should answer `ok`.

## Run a job by hand
```
curl -X POST -H "Authorization: Bearer <your secret>" https://<your-service>.onrender.com/run/ping
```

## Call it from a scheduler (cron-job.org)
1. Create a cron job with URL `https://<your-service>.onrender.com/run/<job>`.
2. Set the method to **POST**.
3. Add a header `Authorization` with value `Bearer <your secret>`.
4. Add a header `X-Tick-Id` so a retry does not run the job twice.
5. A free Render service sleeps when idle. Schedule a call to `/ping` one minute before the job call, or add `?wait=0` to the job URL. With `?wait=0` you get an instant answer and the job runs after it.

## Add a job
1. Open `aa-conf-main.json` and add an entry to `jobs`: a short lowercase name and the exact program to run.
2. Example: `{ "name": "hello", "argv": ["/bin/echo", "hi"], "time_seco": 30 }`.
3. Push the change. Render rebuilds by itself.
4. Check the file on your PC first: `ru-runn-clou check`.

## Errors
| You see | Meaning | Fix |
|---|---|---|
| 401 | Wrong or missing token | Check the `Authorization` header |
| 404 | Unknown job or address | Check the job name in the config |
| 409 | Another job is running | Call again in a moment |
| 413 | Request body too big | Send no body |
| 503 | Too many calls at once | Call again in a moment |
| Start error "set env RUNN_TOKEN" | Token missing or under 32 characters | Fix the setting in Render |
| Slow first call | The free host was asleep | Call `/ping` first |

## Stop it
In Render, open the service and click **Suspend**.
