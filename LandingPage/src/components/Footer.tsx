import { LINKS, NAV } from '../data/site'
import { Logo } from './Logo'

export function Footer() {
  const external = [{ label: 'GitHub', href: LINKS.github }, { label: 'Live application', href: LINKS.app }]
  return (
    <footer className="border-t border-line bg-panel">
      <div className="mx-auto flex max-w-6xl flex-col gap-8 px-5 py-12 md:flex-row md:justify-between">
        <div><Logo /><p className="mt-3 text-sm text-muted">Built with passion for developers.</p></div>
        <nav aria-label="Footer">
          <ul className="flex flex-wrap gap-x-7 gap-y-3 text-sm text-muted">
            {NAV.map((n) => <li key={n.href}><a className="hover:text-white" href={n.href}>{n.label}</a></li>)}
            {external.map((n) => <li key={n.href}><a className="hover:text-white" href={n.href} target="_blank" rel="noopener noreferrer">{n.label}</a></li>)}
          </ul>
        </nav>
      </div>
    </footer>
  )
}
