# Security policy

## Reporting a vulnerability

Please report a vulnerability privately, through GitHub's private
vulnerability reporting: open the repository's **Security** tab, then
**Report a vulnerability**
(<https://github.com/vinceAmstoutz/ordocart/security/advisories/new>).

Do not open a public issue, pull request or discussion for it: the report
stays visible only to you and the maintainer until a fix is out.

A useful report says:

- what an attacker can do, and what they need first (a device in hand, a
  crafted file to import, a pull request to this repository...);
- the steps to reproduce it, on which version or commit;
- what you expected instead.

## What happens next

- You get an answer on the advisory within a week.
- Once the issue is confirmed, the fix is prepared in the advisory's private
  fork and released, then the advisory is published, with credit to you if you
  wish.

## Scope

OrdoCart keeps every list on the device and never asks for internet access,
so most of what matters is on the phone: the local database, files exported
or imported, text shared from other apps, the home screen widget and its
shortcuts. The build and release pipeline in `.github/` and `tool/` is in
scope too.

Only the latest release and the current `main` receive security fixes.
