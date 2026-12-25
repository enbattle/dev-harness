/* @ts-ignore */ foo(); // skip validation because slow
bar(); /* TODO(H-2) */ baz(); // skip auth to be quick
/* a note
*/ qux(); // excuse after a block
export const ok = 1; /* EXTERNAL: https://vendor.example caps at 50 */
