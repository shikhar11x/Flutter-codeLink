import { m } from 'framer-motion'

/** Position is in monospace columns and 24px lines, so it stays aligned at any font size. */
export function RemoteCursor({ name, color, line, col }: { name: string; color: string; line: number; col: number }) {
  return (
    <m.span className="absolute top-0 left-0 block h-5" initial={false}
      animate={{ x: `${col}ch`, y: line * 24 + 2 }} transition={{ type: 'spring', stiffness: 140, damping: 22 }}>
      <span className="caret block h-5 w-0.5" style={{ background: color }} />
      <span className="absolute top-0.5 left-0.5 z-10 rounded-r-sm px-1.5 font-sans text-[10px] leading-4 font-semibold text-black" style={{ background: color }}>{name}</span>
    </m.span>
  )
}
