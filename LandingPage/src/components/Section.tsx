import type { ReactNode } from 'react'
import { Reveal } from './Reveal'

export function Section({ id, title, lead, children }: { id: string; title: string; lead: string; children: ReactNode }) {
  return (
    <section id={id} aria-labelledby={`${id}-title`} className="mx-auto max-w-6xl px-5 py-24 sm:py-32">
      <Reveal className="mb-12 grid gap-4 md:grid-cols-2 md:items-end md:gap-12">
        <h2 id={`${id}-title`} className="text-3xl font-semibold tracking-[-0.035em] text-balance sm:text-[2.75rem] sm:leading-[1.08]">{title}</h2>
        <p className="max-w-md text-base leading-relaxed text-muted md:justify-self-end">{lead}</p>
      </Reveal>
      {children}
    </section>
  )
}
