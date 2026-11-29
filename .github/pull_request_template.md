<!-- Thanks for the pull request! -->

*Describe what this pull request changes and why. Before/after screenshots help for anything visual.*

*Link the issue it fixes, if any (`Fixes #123`).*

## Trying this branch

```yaml
dependencies:
  una:
    git:
      url: https://github.com/serverpod/una
      ref: your-branch-name
```

## Checklist

- [ ] I read the [contributor guide] and followed it.
- [ ] Public members I added or changed have doc comments (`///`).
- [ ] I added tests for the change, and `flutter analyze` and `flutter test` pass in the package and in `example/`.
- [ ] I regenerated what my change affects (component themes, translations, the agent skill, `test/public_api.txt`).
- [ ] I added a summary to `CHANGELOG.md`, with any renamed or removed public API under "Changed".

[contributor guide]: https://github.com/serverpod/una/blob/main/CONTRIBUTING.md
