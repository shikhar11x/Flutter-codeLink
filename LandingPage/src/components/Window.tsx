import type { ReactNode } from 'react'

export function Window({ title, right, children }: { title: string; right?: ReactNode; children: ReactNode }) {
  return (
    <div className="overflow-hidden rounded-xl border border-white/12 bg-panel text-left shadow-[0_40px_100px_-30px_rgb(0_0_0/0.9),0_0_80px_-30px_rgb(139_124_255/0.4)]">
      <div className="flex h-11 items-center gap-3 border-b border-line px-4">
        <span aria-hidden="true" className="flex gap-1.5">{[0, 1, 2].map((i) => <i key={i} className="size-2.5 rounded-full bg-white/15" />)}</span>
        <span className="min-w-0 truncate font-mono text-xs text-faint">{title}</span>
        <div className="ml-auto flex items-center gap-2">{right}</div>
      </div>
      {children}
    </div>
  )
}

export const PEOPLE = [
  { name: 'Asha', color: '#b4a7ff' },
  { name: 'Dev', color: '#6fb8ff' },
  { name: 'Mira', color: '#7ee7a8' },
]

export function Avatars() {
  return (
    <ul className="flex -space-x-1.5" aria-label="Collaborators online: Asha, Dev, Mira">
      {PEOPLE.map((p) => <li key={p.name} aria-hidden="true" className="grid size-6 place-items-center rounded-full border-2 border-panel text-[10px] font-bold text-black" style={{ background: p.color }}>{p.name[0]}</li>)}
    </ul>
  )
}
