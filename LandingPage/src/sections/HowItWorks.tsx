import { Reveal } from '../components/Reveal'
import { Section } from '../components/Section'

const STEPS = [
  { n: '01', title: 'Create a Workspace', text: 'Start a collaborative coding session.', demo: <><span className="text-faint">~ $</span> codelink new</> },
  { n: '02', title: 'Invite Your Team', text: 'Share a QR code or link with collaborators.', demo: <>codelink-11x.vercel.app/<span className="text-violet">your-pad</span></> },
  { n: '03', title: 'Code & Execute', text: 'Edit code together in real time and execute it.', demo: <><span className="text-mint">›</span> exit code 0</> },
]

export function HowItWorks() {
  return (
    <Section id="how-it-works" title="From empty pad to running code" lead="Three steps, and the second one is just sending a link.">
      <ol className="grid gap-10 md:grid-cols-3 md:gap-0">
        {STEPS.map((s, i) => (
          <li key={s.n}>
            <Reveal delay={i * 0.1}>
              <div className="flex items-center gap-4">
                <span className="grid size-11 shrink-0 place-items-center rounded-full border border-violet/40 bg-violet/10 font-mono text-sm">{s.n}</span>
                <span aria-hidden="true" className={`h-px flex-1 bg-gradient-to-r from-violet/40 to-azure/10 ${i === 2 ? 'md:invisible' : ''}`} />
              </div>
              <div className="pt-6 md:pr-8">
                <h3 className="text-xl font-semibold tracking-tight">{s.title}</h3>
                <p className="mt-2 text-sm text-muted">{s.text}</p>
                <p className="mt-5 truncate rounded-lg border border-line bg-panel px-4 py-3 font-mono text-xs text-zinc-300">{s.demo}</p>
              </div>
            </Reveal>
          </li>
        ))}
      </ol>
    </Section>
  )
}
