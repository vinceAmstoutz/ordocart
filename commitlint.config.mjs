// Conventional Commits, narrowed to this repository's vocabulary.
//
// Scopes are an enum rather than free text on purpose: a scope that can be
// anything conveys nothing, and the layer names double as a reminder of where
// the change is allowed to reach.
export default {
  extends: ['@commitlint/config-conventional'],
  rules: {
    'type-enum': [
      2,
      'always',
      [
        'feat',
        'fix',
        'refactor',
        'test',
        'docs',
        'build',
        'ci',
        'chore',
        'perf',
        'style',
        'revert',
      ],
    ],
    'scope-empty': [2, 'never'],
    'scope-enum': [
      2,
      'always',
      [
        'domain',
        'application',
        'infrastructure',
        'mobile',
        'arch',
        'ci',
        'deps',
        'l10n',
        'repo',
      ],
    ],
    'subject-case': [2, 'always', 'lower-case'],
    'subject-full-stop': [2, 'never', '.'],
    'subject-empty': [2, 'never'],
    'header-max-length': [2, 'always', 72],
    // Off: Conventional Commits sets no body line limit, and Dependabot writes
    // its update list and links on lines it does not wrap.
    'body-max-line-length': [0],
  },
};
