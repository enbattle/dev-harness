// @ts-ignore the types lie here
foo();
bar(); // eslint-disable-line no-console we just need it
// eslint-disable-next-line no-console -- H-9 vendor logger
baz();
// @ts-expect-error
qux();
//go:generate stringer -type=Pill
/* eslint no-console: off */
// eslint-disable-next-line no-console upstream: wrong.
log();
// @ts-ignore API BUG
run();
// eslint-disable-next-line @typescript-eslint/no-explicit-any
let z: any;
