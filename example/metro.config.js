const { getDefaultConfig } = require('expo/metro-config');
const path = require('path');

const config = getDefaultConfig(__dirname);

// The package is the folder above. `experiments.autolinkingModuleResolution` in app.json makes sure that react,
// react-native and expo, which it has installed too, are only bundled once.
config.watchFolders = [path.resolve(__dirname, '..')];

module.exports = config;
