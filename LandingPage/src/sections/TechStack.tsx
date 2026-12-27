import { SquareTerminal } from 'lucide-react'
import { siExpress, siFlutter, siNodedotjs, siPostgresql, siSocketdotio } from 'simple-icons'
import { Reveal } from '../components/Reveal'
import { Section } from '../components/Section'

const STACK = [
  { name: 'Flutter', role: 'Web client', path: siFlutter.path, color: '#54c5f8' },
  { name: 'Node.js', role: 'Server runtime', path: siNodedotjs.path, color: '#7cc56a' },
  { name: 'Express.js', role: 'REST API', path: siExpress.path, color: '#ffffff' },
  { name: 'Socket.IO', role: 'Live events', path: siSocketdotio.path, color: '#ffffff' },
  { name: 'PostgreSQL', role: 'Pads and users', path: siPostgresql.path, color: '#7ea6e0' },
  { name: 'OneCompiler API', role: 'Code execution', path: null, color: '#b4a7ff' },
]

export function TechStack() {
  return (
    <Section id="tech-stack" title="What it runs on" lead="A Flutter Web client talks to a Node.js server over REST and Socket.IO.">
      <Reveal>
        <ul className="grid grid-cols-2 gap-px overflow-hidden rounded-2xl border border-line bg-line lg:grid-cols-3">
          {STACK.map((t) => (
            <li key={t.name} className="group flex flex-col gap-3 bg-panel p-5 transition-colors hover:bg-raised sm:flex-row sm:items-center sm:gap-4 sm:p-7">
              <span aria-hidden="true" className="text-faint transition-colors group-hover:text-(--brand)" style={{ '--brand': t.color } as React.CSSProperties}>
                {t.path ? <svg viewBox="0 0 24 24" className="size-7" fill="currentColor"><path d={t.path} /></svg> : <SquareTerminal className="size-7" />}
              </span>
              <span><span className="block text-sm font-medium sm:text-base">{t.name}</span><span className="block text-xs text-muted sm:text-sm">{t.role}</span></span>
            </li>
          ))}
        </ul>
      </Reveal>
    </Section>
  )
}
