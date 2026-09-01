# Configuration Glossary

## Language capability

The editor behavior provided for a programming or markup language, including parsing, language-server support, formatting, and language-specific actions.

## Project context

The project root, identity, and paths used by an operation. A Neovim session has one project context for integrations that initialize once; buffer-aware operations may resolve a context from the active file.

## Interaction

A user action assigned to a key sequence in a specific mode and scope. Every interaction has one owner; more specific scopes may deliberately replace broader behavior.
