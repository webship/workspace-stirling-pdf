---
name: stirling-pdf-scenarios
description: Write webship-js scenarios for a Stirling-PDF site (the web PDF toolkit) in the Webship Workspace from phrases that exist — the step pack's steps by area (the tools list, its greyed-out tools and its search, adding PDF files and the work area, a tool's options, running it and its result or message, downloading the result and checking its pages, turn and size, the settings kept in the browser, the server's own API), the PDF files the pack ships, the traps found on a real site, and five features that pass on a site built with the test settings. Use when writing or fixing a scenario for the PDF tools, choosing a step for a merge, split, rotation or compression, or turning a manual check of the app into a feature.
---

# stirling-pdf-scenarios

Scenarios for a site built with the Stirling-PDF plugin (`bash cmd-stirling-pdf-project.sh <site> --install`: the web
PDF toolkit from its ultra-lite image in a container of its own, no login, its web app and its API at the project's
address) in a container-based workspace (DDEV by default), tested with webship-js and `@webship-js/stirling-pdf-steps`
once `bash cmd-tools-testing.sh <site>` set the project up. Every phrase below exists in the pack or in webship-js; a
scenario names no platform.

## What the build gives the site, and the files

No accounts: the app is opened without signing in. With `--install`: English only. No server-side file storage: the
files a scenario adds stay in the browser, so a suite keeps nothing on the server. The pack ships small PDF files of
its own, found when the project's `tests/assets/` has none of that name: `three-pages.pdf` (3 pages, A4, 595 by 842
points), `one-page.pdf` (1 page, US Letter, 612 by 792), `two-pages.pdf` (2 pages, A5 landscape, 595 by 420),
`pictures.pdf` (2 pages with large pictures, for compression) and `not-a-pdf.pdf` (a text file, refused).

## The tools list

```gherkin
Given I am on the PDF tools
Then the tools list should offer "Merge"
Then the "Split" tool should be available
Then the "Recognize Text (OCR)" tool should be unavailable
When I choose the "Rotate" tool
Then the "Rotate" tool should be open
When I go back to all tools
When I search the tools for "rota"
Then the tool search should offer "Rotate"
When I choose "Rotate" from the tool search
```

## Files and the work area

```gherkin
When I add the PDF files "three-pages.pdf, one-page.pdf"
Then the file list should show "three-pages.pdf"
When I switch to the "Active Files" view
Then the file "three-pages.pdf" should have 3 pages
Then the files should come in the order "three-pages.pdf, one-page.pdf"
When I sort the files by "File Name" in ascending order
When I undo the result
```

## A tool's options and its run

```gherkin
When I choose "Page Numbers" in the tool
When I fill in "Enter pages to split on" in the tool with "1"
When I fill in "Quality Adjustment" in the tool with "9"
When I tick "Add a bookmark for each file" in the tool
Then "Apply Grayscale for Compression" should not be ticked in the tool
When I press "Rotate Clockwise" in the tool
Then the tool should be ready to run
Then the run button should read "Merge (2 files)"
When I run the tool
Then the tool should show its result
Then the tool should show 2 results
Then the result should be named "merged_three-pages.pdf"
Then the tool should report "damaged"
```

## The result

```gherkin
When I download the result
Then the downloaded file name should be "merged_three-pages.pdf"
Then the downloaded PDF should have 4 pages
Then every page of the downloaded PDF should be turned 90 degrees
Then page 4 of the downloaded PDF should measure 612 by 792 points
Then the downloaded PDF should be at most 20% the size of "pictures.pdf"
```

## The settings and the server

```gherkin
When I open the settings
Then the settings should list the section "Downloads"
When I choose the "Dark" theme
Then the app should be drawn in dark colours
When I turn on "Hide unavailable tools" in the settings
Then "Hide unavailable tools" should be on in the settings
Then the server should report the status "UP"
Then the server should run the release "3.6"
Then the server should offer the operation "merge-pdfs"
Then the server should not offer the operation "ocr-pdf"
```

## Traps found on a real site

- A tool's run button stays disabled until the tool has what it needs: a split needs a method first.
- A tool's result replaces the file it was made from in the work area; "Undo" brings the file back.
- A split's download is a zip archive; check it with webship-js's own step
  `Then the downloaded file should be a zip archive containing the following files named:`.
- The ultra-lite image has no OCR engine, Ghostscript or qpdf: OCR, auto-rotate and a few conversions are greyed out.
  Compression scales pictures down in Java, so only a file with large pictures shrinks much.
- The views and the theme are segmented choices whose radios are hidden under their labels: the steps click the label.
- The app asks the server for things this edition does not have (404): the pack's `javascript.ignore` names them.

## The book

For any automated functional testing in this work (a Gherkin feature, a step definition, choosing a
step, a test run and its failures), read the book *Automated Functional Testing Recipes* first.

- **Where.** Use the first that exists: `.claude/automated-functional-testing-recipes/` in the project,
  `~/.claude/automated-functional-testing-recipes/` (installed by webship/webship-js-ai-agent,
  webship/webship-js-skills or webship/ai-agents), or
  https://github.com/webship/webship-js-ai-agent/tree/2.0.x/automated-functional-testing-recipes
- **How.** Its `README.md` first, then the chapter that matches the task (one file per chapter,
  named by its subject), not the single complete file.
- **Which wins.** The installed webship-js package and the step pack are the source of truth for
  step phrasing. When they differ from the book, follow them and say so.
- **For Stirling-PDF.** Start with `ch07-waiting-dynamic-content.md` (waiting on the app's own signals, never on the clock)
  and `ch11-api-testing-recipes.md` (the server's own API).

## Examples

Five features that pass on a site built with `--install`, in `examples/`: `examples/tools.feature`,
`examples/merge.feature`, `examples/split.feature`, `examples/rotate.feature`, `examples/settings.feature`.
