const { defineConfig } = require('eslint/config');
const universe = require('eslint-config-universe/flat/native');
const universeNode = require('eslint-config-universe/flat/node');

module.exports = defineConfig([
  { ignores: ['build', 'example/ios', '**/node_modules', '**/.expo'] },
  ...universe,
  { files: ['test/**', 'scripts/**', '*.cjs', 'example/metro.config.js'], extends: [universeNode] },
]);
