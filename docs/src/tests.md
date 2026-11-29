---
title: Tests and fidelity
lead: How ringdoc is checked.
---

## The test

```
ring samples/UsingRingDoc/tests/run.ring
```

builds `samples/UsingRingDoc/hello` (the site and the PDF) and checks the pages: the sidebar, the output of the program, the reference entries, the search index, the PDF page and the PDF file.

## Same pages as RingDotNet

ringdoc was made from the tools of the RingDotNet documentation. Building the 193 Markdown pages of RingDotNet with ringdoc gives article bodies that are byte for byte the pages RingDotNet made with its own tools.
