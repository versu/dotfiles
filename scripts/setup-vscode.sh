#!/bin/bash

set -eux

### common ###
code --install-extension eamodio.gitlens
# code --install-extension mhutchie.git-graph
code --install-extension ms-azuretools.vscode-docker
code --install-extension wmaurer.change-case
code --install-extension dotjoshjohnson.xml
code --install-extension christian-kohler.path-intellisense
# markdown table formatter
code --install-extension takumii.markdowntable
# markdown preview enhanced
code --install-extension shd101wyy.markdown-preview-enhanced
# office viewer(wysiwyg markdown editor, office document viewer)
code --install-extension cweijan.vscode-office
 
### Python ##
# code --install-extension ms-python.python
 
### C# ###
# csharp development kit
# code --install-extension ms-dotnettools.csdevkit
# .editorconfig support
# code --install-extension editorconfig.editorconfig

### shell ###
# linter
code --install-extension foxundermoon.shell-format
# formatter
code --install-extension timonwong.shellcheck

### Claude Code ###

# Claude code extension
code --install-extension anthropic.claude-code

# display Claude ratelimit status in the vscode status bar
code --install-extension long-kudo.vscode-claude-status
