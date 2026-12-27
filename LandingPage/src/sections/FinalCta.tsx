import { ArrowUpRight } from 'lucide-react'
import { Button } from '../components/Button'
import { GithubIcon } from '../components/GithubIcon'
import { Reveal } from '../components/Reveal'
import { LINKS } from '../data/site'

export function FinalCta() {
  return (
    <section aria-labelledby="cta-title" className="relative isolate overflow-hidden border-t border-line px-5 py-28 text-center sm:py-40">
      <div aria-hidden="true" className="aurora absolute inset-0 -z-10" />
      <Reveal>
        <h2 id="cta-title" className="mx-auto max-w-2xl text-4xl font-semibold tracking-[-0.045em] text-balance sm:text-6xl">Your next coding session starts here.</h2>
        <p className="mx-auto mt-5 max-w-md text-muted">Bring your team together and experience real-time collaborative coding.</p>
        <div className="mt-9 flex flex-col justify-center gap-3 sm:flex-row">
          <Button href={LINKS.app}>Start Coding Now <ArrowUpRight className="size-4" /></Button>
          <Button href={LINKS.github} variant="secondary"><GithubIcon /> View Source Code</Button>
        </div>
      </Reveal>
    </section>
  )
}
