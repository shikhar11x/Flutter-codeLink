import { Link2, PanelsTopLeft, Play, RefreshCw, ShieldCheck, Users } from 'lucide-react'
import type { PointerEvent } from 'react'
import { Reveal } from '../components/Reveal'
import { Section } from '../components/Section'

const FEATURES = [
  { icon: Users, title: 'Real-Time Collaboration', text: 'Multiple developers can work on the same code simultaneously.' },
  { icon: Play, title: 'Instant Code Execution', text: 'Execute code directly through OneCompiler integration.' },
  { icon: Link2, title: 'Shareable Workspaces', text: 'Invite collaborators using a link or QR code.' },
  // The app does not enforce roles on the server yet, so this copy makes no security promise.
  { icon: ShieldCheck, title: 'Role-Based Access', text: 'Owner, Editor and Viewer roles designed into the interface.' },
  { icon: RefreshCw, title: 'Live Synchronization', text: 'Changes are synchronized using WebSocket communication.' },
  { icon: PanelsTopLeft, title: 'Developer-Friendly Interface', text: 'Simple and intuitive coding workspace.' },
]

const spotlight = (e: PointerEvent<HTMLElement>) => {
  const box = e.currentTarget.getBoundingClientRect()
  e.currentTarget.style.setProperty('--x', `${e.clientX - box.left}px`)
  e.currentTarget.style.setProperty('--y', `${e.clientY - box.top}px`)
}

export function Features() {
  return (
    <Section id="features" title="Everything a shared session needs" lead="Open a pad, bring people in and run what you wrote, all from the same browser tab.">
      <ul className="grid gap-4 sm:grid-cols-2 lg:grid-cols-3">
        {FEATURES.map(({ icon: Icon, title, text }, i) => (
          <li key={title}>
            <Reveal delay={(i % 3) * 0.06} className="h-full">
              <article onPointerMove={spotlight} className="group relative h-full overflow-hidden rounded-2xl border border-line bg-panel p-7 transition-colors duration-300 hover:border-white/20">
                <div aria-hidden="true" className="absolute inset-0 bg-[radial-gradient(260px_circle_at_var(--x,50%)_var(--y,0%),rgb(139_124_255/0.13),transparent_70%)] opacity-0 transition-opacity duration-300 group-hover:opacity-100" />
                <div className="relative">
                  <Icon className="size-5 text-azure transition-transform duration-300 group-hover:-translate-y-0.5" aria-hidden="true" />
                  <h3 className="mt-10 text-[17px] font-semibold tracking-tight">{title}</h3>
                  <p className="mt-2 text-sm leading-relaxed text-muted">{text}</p>
                </div>
              </article>
            </Reveal>
          </li>
        ))}
      </ul>
    </Section>
  )
}
