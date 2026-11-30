# Settings (aa-conf-main.json)
The file sits next to the program. A missing file means the defaults below. A wrong name or value stops the start with an error.

| Setting | Does | Default | Allowed |
|---|---|---|---|
| bind_host | Address to listen on | 0.0.0.0 | any IPv4 |
| port_defa | Port when the PORT setting is not set | 10000 | 1–65535 |
| port_envz | Name of the port setting | PORT | text |
| toke_envz | Name of the secret setting | RUNN_TOKEN | text |
| toke_minz | Shortest secret allowed | 32 | 16–256 |
| conn_maxz | Calls handled at once | 8 | 1–64 |
| head_dead_msec | Time a call has to finish sending (ms) | 10000 | 1000–60000 |
| outp_maxz | Longest job output kept (bytes) | 16384 | 256–65536 |
| jobs | The list of jobs that may run | one job: ping | 1–64 entries |

## A job
| Field | Does | Default | Allowed |
|---|---|---|---|
| name | Name used in the web address | required | a–z, 0–9, `-`, up to 32 characters, no repeats |
| argv | The program and its arguments, exactly as run | empty = built-in test job | list of non-empty text |
| time_seco | Seconds before the job is stopped | 60 | 1–3600 |

## Settings in the host (never in a file)
| Name | Does |
|---|---|
| RUNN_TOKEN | The secret. Required. |
| PORT | Port to listen on. Render sets it. |

## Files
`ru-runn-clou` (program) · `aa-conf-main.json` (settings) · `Dockerfile` (how Render builds it).
