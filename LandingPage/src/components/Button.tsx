import type { ReactNode } from 'react'

const styles = {
  primary: 'bg-white text-black hover:bg-zinc-200 shadow-[0_0_0_1px_rgb(255_255_255/0.2),0_8px_30px_-6px_rgb(139_124_255/0.55)]',
  secondary: 'border border-line bg-white/[0.03] text-white hover:border-white/25 hover:bg-white/[0.07]',
}

export function Button({ href, variant = 'primary', small, children }: { href: string; variant?: keyof typeof styles; small?: boolean; children: ReactNode }) {
  return (
    <a href={href} target="_blank" rel="noopener noreferrer"
      className={`inline-flex items-center justify-center gap-2 rounded-lg font-medium transition duration-200 hover:-translate-y-px ${small ? 'h-9 px-3.5 text-sm' : 'h-11 px-5 text-[15px]'} ${styles[variant]}`}>
      {children}
      <span className="sr-only"> (opens in a new tab)</span>
    </a>
  )
}
