import { QrCode, Radio, Timer, Users } from 'lucide-react'

const ITEMS = [
  { icon: Radio, title: 'WebSockets', text: 'Real-time collaboration powered by WebSockets.' },
  { icon: Users, title: '100+ sessions', text: '100+ friend testing sessions.' },
  { icon: Timer, title: '300ms', text: '300ms debounced synchronization.' },
  { icon: QrCode, title: 'QR or link', text: 'QR code and shareable link access.' },
]

export function Highlights() {
  return (
    <section aria-label="Project highlights" className="border-y border-line bg-panel">
      <ul className="mx-auto grid max-w-6xl grid-cols-2 gap-px bg-line lg:grid-cols-4">
        {ITEMS.map(({ icon: Icon, title, text }) => (
          <li key={title} className="bg-panel p-5 sm:p-8">
            <Icon className="mb-4 size-5 text-violet" aria-hidden="true" />
            <p className="text-lg font-semibold tracking-tight sm:text-2xl">{title}</p>
            <p className="mt-1.5 text-sm leading-relaxed text-muted">{text}</p>
          </li>
        ))}
      </ul>
    </section>
  )
}
