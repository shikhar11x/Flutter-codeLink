import { LazyMotion, MotionConfig, domAnimation } from 'framer-motion'
import { Navbar } from './components/Navbar'
import { Footer } from './components/Footer'
import { Hero } from './sections/Hero'
import { Highlights } from './sections/Highlights'
import { Features } from './sections/Features'
import { HowItWorks } from './sections/HowItWorks'
import { Showcase } from './sections/Showcase'
import { TechStack } from './sections/TechStack'
import { About } from './sections/About'
import { FinalCta } from './sections/FinalCta'

export default function App() {
  return (
    <LazyMotion features={domAnimation} strict>
      <MotionConfig reducedMotion="user">
        <a href="#main" className="sr-only z-50 rounded-md bg-white px-4 py-2 text-black focus:not-sr-only focus:fixed focus:top-3 focus:left-3">Skip to content</a>
        <Navbar />
        <main id="main" className="overflow-x-clip">
          <Hero />
          <Highlights />
          <Features />
          <HowItWorks />
          <Showcase />
          <TechStack />
          <About />
          <FinalCta />
        </main>
        <Footer />
      </MotionConfig>
    </LazyMotion>
  )
}
