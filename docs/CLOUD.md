# Cloud generation: the plan

Not built yet. This is the design to work from, so nothing about keys, credits or billing has to be
improvised later.

## Shape

```
Caddy (HTTPS)  →  FastAPI on 127.0.0.1:8787
                     POST /device      mint a signed device token (no account)
                     POST /purchase    Paystack webhook: add credits
                     POST /generate    check credits, call the model, return a job id
                     GET  /job/{id}    status, then a download URL
                     /var/lib/homecraft/clips/   MP4s, deleted after 7 days
                   SQLite: devices, credits, jobs
```

A 2 vCPU / 2 GB VPS is enough while generation is done by an API (LTX or Veo). Generation on our own
GPU would need a GPU host; that is a later decision.

## Rules

- The model key lives in `/etc/homecraft/env` (root, chmod 600), read by systemd. Never in the APK,
  never in git, never in a chat message.
- Device tokens are HMACs over `device|credits|expiry` signed with a server secret, so a modified
  app cannot mint balance.
- Failed generations refund the credit, automatically.
- Clips are deleted after 7 days; the app keeps its own copy in the project.
- The cloud tab says plainly that the clip is sent to our server, because the rest of the app does
  not send anything anywhere.

## Pricing

KES 500 for 8 generations of 5–8 s at 720p. At LTX-class API prices that is a 65–80 % margin; at
Veo prices it is a loss, so Veo, if used at all, is a single premium generation priced above cost.

## Deploy, in order

1. DNS: `api.<domain>` → the VPS.
2. `apt install python3-venv caddy`; clone the service to `/opt/homecraft-api`.
3. systemd unit `homecraft-api` with `EnvironmentFile=/etc/homecraft/env`.
4. Caddyfile: reverse proxy to `127.0.0.1:8787`.
5. Paystack webhook → `https://api.<domain>/purchase`.
6. Nightly cron: delete clips older than 7 days and expired tokens.

## Open decisions

- LTX first (key in hand), Veo when the account is enabled.
- Paystack (KES, M-Pesa) versus a manual credit code for testing the flow first.
