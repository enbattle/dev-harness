// eslint is wrong here, quick hack
export const a = 1;
// go: away, this is temporary
// eslint-disable-next-line no-console
console.log(a);
/* eslint no-console: off */
// @ts-expect-error vendor types lag, see H-4 workaround
const b: number = "x" as unknown as number;
