# Contributing to Arion ERP

## Branching Strategy

Each developer works on their own branch:

- `main`: Stable integrated code.
- `team/khalaf`: Khalaf's development branch.
- `team/abdelrahman`: Abdelrahman's development branch.
- `team/ayman`: Ayman's development branch.
- `team/elmasry`: Elmasry's development branch.

## Development Workflow

1. Work on your personal branch.
2. Get the latest changes from `main`.
3. Implement your changes.
4. Build and test your code.
5. Commit and push your changes.
6. Open a Pull Request targeting `main`.
7. Wait for the repository owner to review and merge it.

## Commit Messages

Use clear commit messages:

- `feat: add product management`
- `fix: resolve validation issue`
- `refactor: improve repository structure`
- `docs: update documentation`
- `chore: update dependencies`

## General Guidelines

- Follow the existing project architecture and conventions.
- Keep commits focused and understandable.
- Discuss significant architecture and database changes before implementation.
- Never commit passwords, API keys, or sensitive configuration.
- Never push directly to `main`.
- Keep your branch synchronized with `main`.

## Pull Requests

- Target `main`.
- Explain what you changed.
- Complete the Pull Request checklist.
- Wait for review before merging.