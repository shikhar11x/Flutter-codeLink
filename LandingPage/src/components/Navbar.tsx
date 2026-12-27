import { useEffect, useState } from 'react'
import { AnimatePresence, m } from 'framer-motion'
import { Menu, X } from 'lucide-react'
import { LINKS, NAV } from '../data/site'
import { Logo } from './Logo'
import { Button } from './Button'
import { GithubIcon } from './GithubIcon'

export function Navbar() {
  const [scrolled, setScrolled] = useState(false)
  const [open, setOpen] = useState(false)

  useEffect(() => {
    const onScroll = () => setScrolled(window.scrollY > 8)
    onScroll()
    window.addEventListener('scroll', onScroll, { passive: true })
    return () => window.removeEventListener('scroll', onScroll)
  }, [])

  useEffect(() => {
    if (!open) return
    const onKey = (e: KeyboardEvent) => e.key === 'Escape' && setOpen(false)
    window.addEventListener('keydown', onKey)
    return () => window.removeEventListener('keydown', onKey)
  }, [open])

  return (
    <header className={`fixed inset-x-0 top-0 z-40 border-b transition-colors duration-300 ${scrolled || open ? 'border-line bg-ink/75 backdrop-blur-xl' : 'border-transparent'}`}>
      <nav aria-label="Main" className="mx-auto flex h-16 max-w-6xl items-center justify-between px-5">
        <a href="#main" aria-label="CodeLink, back to top"><Logo /></a>
        <ul className="hidden items-center gap-7 text-sm text-muted md:flex">
          {NAV.map((n) => <li key={n.href}><a className="transition-colors hover:text-white" href={n.href}>{n.label}</a></li>)}
        </ul>
        <div className="flex items-center gap-2">
          <a href={LINKS.github} target="_blank" rel="noopener noreferrer" aria-label="CodeLink on GitHub" className="hidden rounded-lg p-2 text-muted transition-colors hover:text-white sm:block">
            <GithubIcon className="size-5" />
          </a>
          <Button href={LINKS.app} small>Try CodeLink</Button>
          <button type="button" className="rounded-lg p-2 md:hidden" aria-expanded={open} aria-controls="mobile-menu" aria-label={open ? 'Close menu' : 'Open menu'} onClick={() => setOpen(!open)}>
            {open ? <X className="size-5" /> : <Menu className="size-5" />}
          </button>
        </div>
      </nav>
      <AnimatePresence>
        {open && (
          <m.ul id="mobile-menu" initial={{ height: 0, opacity: 0 }} animate={{ height: 'auto', opacity: 1 }} exit={{ height: 0, opacity: 0 }} className="overflow-hidden border-t border-line px-5 md:hidden">
            {[...NAV, { label: 'GitHub', href: LINKS.github }].map((n) => (
              <li key={n.href}><a className="block py-3.5 text-muted hover:text-white" href={n.href} onClick={() => setOpen(false)}>{n.label}</a></li>
            ))}
          </m.ul>
        )}
      </AnimatePresence>
    </header>
  )
}
