import js from '@eslint/js'
import vue from 'eslint-plugin-vue'
import ts from 'typescript-eslint'
import vueParser from 'vue-eslint-parser'

export default [
  { ignores: ['dist/**'] },
  js.configs.recommended,
  ...ts.configs.recommended,
  // Error-prevention rules only: formatting rules would rewrite the whole starter.
  ...vue.configs['flat/essential'],
  {
    files: ['**/*.vue'],
    languageOptions: {
      parser: vueParser,
      parserOptions: { parser: ts.parser },
    },
    rules: {
      // vue-tsc reports undefined names; this rule does not know the DOM globals.
      'no-undef': 'off',
    },
  },
  {
    // The page components of the starter have one-word names (Login, Welcome, ...).
    files: ['src/components/*.vue'],
    rules: { 'vue/multi-word-component-names': 'off' },
  },
]
