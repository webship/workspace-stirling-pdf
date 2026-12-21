Write and run the webship-js scenarios of one area of a Stirling-PDF site (the tools list, a tool and its result, the settings, the server's own API), from the step pack's own phrases.

The launch command below is for Claude Code, the default; the text between the triple quotes can be given to another AI CLI as it is.

```
claude --permission-mode bypassPermissions """
Write and run the scenarios of <area> for the Stirling-PDF site <site> of this sites folder
# ~/workspace/<dev|test|sandboxes|demos> · https://<site>.ddev.site · container-based (DDEV by default)
# the area: <the tools list|a tool and its result|the settings|the server's own API>
# every phrase from the step pack or webship-js (the stirling-pdf-scenarios skill lists them by area): never invent a step, never name the platform in a step phrase
# this edition has no accounts: open the app without signing in; a suite keeps nothing on the server; add small PDF files of your own from tests/assets/, never a real document
# a feature to write or a run to read: the book Automated Functional Testing Recipes first (its README.md, then the matching chapter), from .claude/automated-functional-testing-recipes/ in the project, ~/.claude/automated-functional-testing-recipes/ or https://github.com/webship/webship-js-ai-agent/tree/2.0.x/automated-functional-testing-recipes

1. bash cmd-tools-testing.sh <site>
   (once: webship-js, the step pack, its settings)
2. Open the pages of the area in the Playwright MCP browser, in a tab of your own; note what a person reads (the names of the tools, a tool's fields and buttons, the run button) and what loads late.
3. Write tests/features/<area>.feature from those notes: one scenario per behaviour.
4. bash cmd-tools-stirling-pdf-cli.sh <site> --counts
5. bash cmd-tools-testing.sh <site> --dry-run --path tests/features/<area>.feature
6. bash cmd-tools-testing.sh <site> --run --path tests/features/<area>.feature
7. Run it a second time, then bash cmd-tools-stirling-pdf-cli.sh <site> --counts again: it must pass again, and the counts must match step 4.

If a scenario fails, read its message and its screenshot, look at the page again in the browser, then fix the scenario, not the step pack.
When the feature is green twice: the scenarios, the steps, and anything the pages did that surprised you.
"""
```
