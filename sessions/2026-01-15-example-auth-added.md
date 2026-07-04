# Session: Added user authentication

**Date:** 2026-01-15
**Focus (ONE-THING):** Users can sign up and log in
**Duration:** ~90 min

---

## Summary
Added email/password auth with the project's backend. Sign-up, log-in, and
log-out work end to end; sessions persist across reloads.

## Done
- [x] `POST /api/auth/register` — creates a user, hashes the password
- [x] `POST /api/auth/login` — issues a session
- [x] Protected route redirects when logged out
- [x] Tests for the happy path + wrong-password case (PR #12, merged)

## Key findings
- Set the session cookie `httpOnly` + `sameSite=lax`: `httpOnly` keeps client JS
  from reading it (mitigates XSS), and the browser resends it automatically, so
  the server restores the session on reload.
- Rate-limit the login route — added a simple per-IP limiter.

## Open items for next session
- [ ] Password reset flow (issue #14)
- [ ] Email verification (issue #15)

---

*Example note — delete this once you've written your own. This is what a good
handover looks like: what shipped, what you learned, and what's next.*
