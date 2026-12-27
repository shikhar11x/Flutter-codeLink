import { Reveal } from '../components/Reveal'
import { Section } from '../components/Section'

const NOTES = [
  { title: 'Sync that waits for a pause', text: 'The client holds changes until typing stops for 300ms, then sends the document to everyone else in the pad’s Socket.IO room.' },
  { title: 'Presence per pad', text: 'The server tracks who is connected to each pad and broadcasts the list whenever someone joins or leaves.' },
  { title: 'Pads that persist', text: 'Edits are written to PostgreSQL, so a person who joins later receives the current content.' },
  { title: 'Execution behind one endpoint', text: 'Python, JavaScript, Java, C++ and Dart are sent through a single route to the OneCompiler API.' },
]

export function About() {
  return (
    <Section id="about" title="Built to make collaboration effortless." lead="CodeLink is an independent developer project, built to explore real-time communication, collaborative development and modern application architecture.">
      <dl className="border-t border-line">
        {NOTES.map((n) => (
          <Reveal key={n.title} className="grid gap-2 border-b border-line py-7 md:grid-cols-2 md:gap-12">
            <dt className="text-lg font-medium tracking-tight">{n.title}</dt>
            <dd className="max-w-lg text-sm leading-relaxed text-muted md:justify-self-end">{n.text}</dd>
          </Reveal>
        ))}
      </dl>
    </Section>
  )
}
