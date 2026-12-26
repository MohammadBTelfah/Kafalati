const swc = (syntax) => [
  '@swc/jest',
  { jsc: { parser: { syntax }, target: 'es2024' }, module: { type: 'commonjs' } },
];

/** @type {import('jest').Config} */
export default {
  testEnvironment: 'node',
  testTimeout: 15_000,
  testMatch: ['<rootDir>/test/**/*.test.ts'],
  globalSetup: '<rootDir>/test/global-setup.ts',
  globalTeardown: '<rootDir>/test/global-teardown.ts',
  // Source uses NodeNext ".js" import suffixes; map them back to the ".ts" files.
  moduleNameMapper: { '^(\\.{1,2}/.*)\\.js$': '$1' },
  transform: { '\\.ts$': swc('typescript'), '\\.js$': swc('ecmascript') },
  // Jest runs CommonJS, so it must transform jose (ES modules only) and the one MongoDB
  // driver file that uses a dynamic import().
  transformIgnorePatterns: ['/node_modules/(?!jose/|mongodb/lib/runtime_adapters)'],
};
