# Rules for Agents

## Mandatory Post-Edit Commit Message Rule

After creating, modifying, or deleting any code or configuration file, you MUST
invoke the `commit-message` skill and follow its instructions to generate a
commit message at the end of your chat response. Do NOT run `git add`, `git
stash`, `git commit`, or any Git commands that modify repository state.
