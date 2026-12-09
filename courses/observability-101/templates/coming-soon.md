{{- define "comingSoon" -}}
::remark-box
---
kind: warning
---

🚧 **This lesson is coming soon.**
::

::image-box
---
:src: __static__/lessons-not-found.svg?v={{ now | unixEpoch }}
:alt: 'Proof that the alerting module works before it's written'
---

Proof that the alerting module works before it's written
::
{{- end -}}
