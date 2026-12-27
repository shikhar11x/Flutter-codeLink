import qrcode from 'qrcode-generator'
import { LINKS } from '../data/site'

const qr = qrcode(0, 'M')
qr.addData(LINKS.app)
qr.make()
const size = qr.getModuleCount()
let path = ''
for (let y = 0; y < size; y++) for (let x = 0; x < size; x++) if (qr.isDark(y, x)) path += `M${x} ${y}h1v1h-1z`

/** A real, scannable code that opens the live app. */
export function ShareQr() {
  return (
    <svg viewBox={`-3 -3 ${size + 6} ${size + 6}`} className="size-32 rounded-lg bg-white" role="img" aria-label="QR code that opens the CodeLink app">
      <path d={path} fill="#000" shapeRendering="crispEdges" />
    </svg>
  )
}
