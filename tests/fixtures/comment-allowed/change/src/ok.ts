// SPDX-License-Identifier: MIT
// eslint-disable-next-line no-console
console.log("http://example.com/path");
const t = `template // not a comment`;
const s = 'single // not a comment';
// EXTERNAL: https://vendor.example/docs returns 200 on errors, so the body is checked.
/**
 * Public API doc.
 */
export function g(): number { return 1; }
// TODO(H-3): drop once the vendor fixes it
/* @ts-nocheck */
