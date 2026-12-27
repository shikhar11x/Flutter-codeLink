import { useState } from 'react'
import { Eye, Pencil, Shield } from 'lucide-react'
import { CodeLines } from '../components/Code'
import { RemoteCursor } from '../components/RemoteCursor'
import { Reveal } from '../components/Reveal'
import { Section } from '../components/Section'
import { ShareQr } from '../components/ShareQr'
import { Avatars, PEOPLE, Window } from '../components/Window'

const ROLES = [
  { name: 'Owner', icon: Shield, note: 'Edits, runs, shares and controls the pad.' },
  { name: 'Editor', icon: Pencil, note: 'Edits and runs code with the team.' },
  { name: 'Viewer', icon: Eye, note: 'Follows along without changing the code.' },
]

const LINES = ['function debounce(fn, wait = 300) {', '  let timer;', '  return (...args) => {', '    clearTimeout(timer);', '    timer = setTimeout(', '      () => fn(...args), wait);', '  };', '}', '', 'const sync = debounce((code) =>', '  socket.emit("code_change", code));']

export function Showcase() {
  const [role, setRole] = useState(0)
  const active = ROLES[role]
  return (
    <Section id="showcase" title="One pad, everyone in it" lead="Switch roles to see how the workspace is designed to look for each person in a session.">
      <Reveal>
        <div role="group" aria-label="Preview as role" className="mb-4 flex flex-wrap items-center gap-2">
          {ROLES.map(({ name, icon: Icon }, i) => (
            <button key={name} type="button" aria-pressed={role === i} onClick={() => setRole(i)}
              className={`inline-flex items-center gap-2 rounded-lg border px-4 py-2 text-sm transition ${role === i ? 'border-violet/60 bg-violet/15 text-white' : 'border-line text-muted hover:text-white'}`}>
              <Icon className="size-3.5" aria-hidden="true" />{name}
            </button>
          ))}
          <p role="status" className="w-full text-sm text-muted sm:ml-3 sm:w-auto">{active.note}</p>
        </div>
        <Window title="codelink-11x.vercel.app/swift-river-4829" right={<Avatars />}>
          <div className="grid lg:grid-cols-[1fr_20rem]">
            <div className="min-w-0">
              {role === 2 && <p className="border-b border-azure/20 bg-azure/10 px-4 py-2 text-xs text-azure">Read-only: you are viewing this pad.</p>}
              <div className="overflow-x-auto py-5">
                <CodeLines lines={LINES}>
                  <RemoteCursor {...PEOPLE[0]} line={3} col={23} />
                  <RemoteCursor {...PEOPLE[2]} line={10} col={35} />
                </CodeLines>
              </div>
              <div className="border-t border-line bg-ink/60 px-4 py-4 font-mono text-xs leading-6">
                <p className="text-faint">› running...</p>
                <p className="text-mint">› synced after 300ms of quiet</p>
                <p className="text-faint">› exit code 0</p>
              </div>
            </div>
            <aside aria-label="Session panel" className="grid content-start border-t border-line sm:grid-cols-2 lg:grid-cols-1 lg:border-t-0 lg:border-l">
              <ul className="space-y-3 p-5 text-sm">
                {PEOPLE.map((p, i) => (
                  <li key={p.name} className="flex items-center gap-3">
                    <span aria-hidden="true" className="grid size-7 place-items-center rounded-full text-xs font-bold text-black" style={{ background: p.color }}>{p.name[0]}</span>
                    {p.name}
                    <span className="ml-auto rounded-full border border-line px-2.5 py-0.5 text-xs text-muted">{['Owner', 'Editor', 'Viewer'][i]}</span>
                  </li>
                ))}
              </ul>
              <div className="flex flex-col items-center gap-3 border-t border-line p-5 sm:border-t-0 lg:border-t">
                <ShareQr />
                <p className="text-center text-xs text-muted">Scan to open CodeLink</p>
              </div>
            </aside>
          </div>
        </Window>
        <p className="mt-3 text-center text-xs text-faint">Interface illustration with sample people and output.</p>
      </Reveal>
    </Section>
  )
}
