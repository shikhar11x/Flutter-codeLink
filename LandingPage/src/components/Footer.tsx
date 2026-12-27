import { ArrowUpRight } from 'lucide-react'
import { LINKS, NAV } from '../data/site'
import { Button } from './Button'
import { Logo } from './Logo'

export function Footer() {
  const external = [
    { label: 'GitHub', href: LINKS.github },
    { label: 'Live application', href: LINKS.app },
  ]

  return (
    <footer className="bg-ink px-5 pb-8 pt-12 sm:pt-16">
      <div className="mx-auto max-w-6xl">
        <div className="grid overflow-hidden rounded-[2rem] border border-line bg-panel shadow-[0_24px_80px_-40px_rgb(139_124_255/0.18)] lg:grid-cols-[0.8fr_1.2fr]">
          <div className="flex flex-col justify-center p-8 sm:p-12 lg:p-16">
            <Logo />
            <p className="mt-5 max-w-xs text-base leading-relaxed text-muted">
              A faster, friendlier way to code together.
            </p>
            <a
              className="mt-7 flex w-fit items-center gap-4 rounded-2xl border border-line bg-white/[0.03] p-3 pr-5 transition hover:border-violet/40 hover:bg-white/[0.06]"
              href="https://github.com/shikhar11x"
              target="_blank"
              rel="noopener noreferrer"
            >
              <img
                className="size-12 rounded-full object-cover ring-2 ring-violet/30"
                src="https://avatars.githubusercontent.com/u/142872564?v=4"
                alt="shikhar11x GitHub profile picture"
                width={48}
                height={48}
                loading="lazy"
                decoding="async"
              />
              <span>
                <span className="block text-xs text-muted">Built by</span>
                <span className="mt-1 block font-semibold text-white">@shikhar11x</span>
              </span>
              <ArrowUpRight className="ml-2 size-4 text-violet" aria-hidden="true" />
              <span className="sr-only"> (opens in a new tab)</span>
            </a>
          </div>

          <div className="border-t border-line p-8 sm:p-12 lg:border-l lg:border-t-0 lg:p-16">
            <p className="flex items-center gap-2 text-xs font-semibold tracking-[0.14em] text-azure">
              <span className="size-2 rounded-full bg-violet" aria-hidden="true" />
              REAL-TIME COLLABORATIVE CODING
            </p>
            <h2 className="mt-7 max-w-xl text-4xl font-semibold leading-[1.05] tracking-[-0.035em] text-white sm:text-5xl">
              Build together.
              <br />
              <span className="bg-gradient-to-r from-violet to-azure bg-clip-text text-transparent">Ship faster.</span>
            </h2>
            <p className="mt-6 max-w-xl text-base leading-relaxed text-muted">
              CodeLink brings your team into one shared editor. See changes live,
              share ideas, and run code together.
            </p>
            <div className="mt-7">
              <Button href={LINKS.app}>
                Open CodeLink
                <ArrowUpRight className="size-4" aria-hidden="true" />
              </Button>
            </div>
          </div>
        </div>

        <div className="flex flex-col gap-4 px-1 pt-6 text-sm text-muted sm:flex-row sm:items-center sm:justify-between">
          <span>Built with care for developers.</span>
          <nav aria-label="Footer">
            <ul className="flex flex-wrap gap-x-5 gap-y-2">
              {NAV.map((item) => (
                <li key={item.href}>
                  <a className="transition hover:text-white" href={item.href}>
                    {item.label}
                  </a>
                </li>
              ))}
              {external.map((item) => (
                <li key={item.href}>
                  <a
                    className="transition hover:text-white"
                    href={item.href}
                    target="_blank"
                    rel="noopener noreferrer"
                  >
                    {item.label}
                  </a>
                </li>
              ))}
            </ul>
          </nav>
        </div>
      </div>
    </footer>
  )
}
