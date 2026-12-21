Build a Stirling-PDF site (the web PDF toolkit) with the step pack's test settings in a sites folder and prove it with its first webship-js feature.

The launch command below is for Claude Code, the default; the text between the triple quotes can be given to another AI CLI as it is.

```
claude --permission-mode bypassPermissions """
Build the Stirling-PDF site named <name> with the step pack's test settings in this sites folder and test it with webship-js
# ~/workspace/<dev|test|sandboxes|demos> · https://<name>.ddev.site · container-based (DDEV by default)
# the builder deletes a project of the same name first: stop if <name> is a site somebody still needs
# two containers, each capped at 1 GB: check free -g and df -h / first, build one site at a time
# the open-source edition only (the ultra-lite image, no login): never enter a licence key, never turn on login or the paid features, no sign-in to any vendor service
# a feature to write or a run to read: the book Automated Functional Testing Recipes first (its README.md, then the matching chapter), from .claude/automated-functional-testing-recipes/ in the project, ~/.claude/automated-functional-testing-recipes/ or https://github.com/webship/webship-js-ai-agent/tree/2.0.x/automated-functional-testing-recipes

1. bash cmd-stirling-pdf-project.sh <name> --install
   (the app from the ultra-lite image, English only)
2. bash cmd-tools-stirling-pdf-cli.sh <name>
   tell me the release and what it holds
3. bash cmd-tools-testing.sh <name>
   webship-js, the step pack, its settings and tests/features/site.feature
4. bash cmd-tools-testing.sh <name> --dry-run --path tests/features/site.feature
5. bash cmd-tools-testing.sh <name> --run --path tests/features/site.feature

If a command fails, show the line that failed and stop. Do not retry with other flags.
When the feature is green: the address, the release, how many scenarios and steps passed.
Then ask me whether to keep the site or remove it with: bash cmd-tools-remove.sh <name>
"""
```
