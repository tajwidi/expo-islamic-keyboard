const { getDefaultConfig } = require('expo/metro-config');
const path = require('path');

const config = getDefaultConfig(__dirname);

// The package is the folder above. `experiments.autolinkingModuleResolution` in app.json makes sure that react,
// react-native and expo, which it has installed too, are only bundled once.
config.watchFolders = [path.resolve(__dirname, '..')];

// Its source calls a file what it's called once it's built, as Node wants it: './layout.js' is layout.ts here.
const source = path.resolve(__dirname, '../src') + path.sep;
config.resolver.resolveRequest = (context, name, platform) => {
  const isBuilt = context.originModulePath.startsWith(source) && /^\.\/.*\.js$/.test(name);
  return context.resolveRequest(context, isBuilt ? name.slice(0, -'.js'.length) : name, platform);
};

module.exports = config;
