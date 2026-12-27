import { m } from 'framer-motion'
import { ArrowUpRight } from 'lucide-react'
import { Button } from '../components/Button'
import { EditorPreview } from '../components/EditorPreview'
import { GithubIcon } from '../components/GithubIcon'
import { LINKS } from '../data/site'

const rise = (delay: number) => ({ initial: { opacity: 0, y: 18 }, animate: { opacity: 1, y: 0 }, transition: { duration: 0.6, delay, ease: [0.22, 1, 0.36, 1] as const } })

export function Hero() {
  return (
    <section aria-labelledby="hero-title" className="relative px-5 pt-32 pb-12 text-center sm:pt-40">
      <div aria-hidden="true" className="aurora pointer-events-none absolute inset-x-0 top-0 -z-10 h-[52rem]" />
      <m.p {...rise(0)} className="mx-auto inline-flex items-center gap-2 rounded-full border border-line bg-white/[0.04] px-3.5 py-1.5 text-xs text-zinc-300">
        <span className="size-1.5 rounded-full bg-mint shadow-[0_0_8px_var(--color-mint)]" aria-hidden="true" />
        Real-time collaboration for developers
      </m.p>
      <m.h1 {...rise(0.08)} id="hero-title" className="mx-auto mt-7 max-w-4xl text-[2.9rem] leading-[1.02] font-semibold tracking-[-0.055em] text-balance sm:text-7xl lg:text-[5.25rem]">
        Code Together. Build Faster.
      </m.h1>
      <m.p {...rise(0.16)} className="mx-auto mt-6 max-w-xl text-base leading-relaxed text-muted sm:text-lg">
        Your team's coding workspace, connected in real time. Write, collaborate, and execute code together — without switching tabs.
      </m.p>
      <m.div {...rise(0.24)} className="mt-9 flex flex-col justify-center gap-3 sm:flex-row">
        <Button href={LINKS.app}>Launch CodeLink <ArrowUpRight className="size-4" /></Button>
        <Button href={LINKS.github} variant="secondary"><GithubIcon /> Explore on GitHub</Button>
      </m.div>
      <m.div {...rise(0.34)} className="mx-auto mt-16 max-w-5xl"><EditorPreview /></m.div>
    </section>
  )
}
