export type ShareFormat = 'square' | 'story';
export type ShareTemplate = 'minimalist' | 'elegant' | 'colorful' | 'dark' | 'gradient';

const palettes: Record<ShareTemplate, { background: string; foreground: string; accent: string }> = {
  minimalist: { background: '#f8fafc', foreground: '#0f172a', accent: '#6b21a8' },
  elegant: { background: '#fff7ed', foreground: '#431407', accent: '#c2410c' },
  colorful: { background: '#fae8ff', foreground: '#581c87', accent: '#a855f7' },
  dark: { background: '#0f172a', foreground: '#f8fafc', accent: '#c084fc' },
  gradient: { background: '#6b21a8', foreground: '#ffffff', accent: '#e9d5ff' },
};

function drawWrappedText(context: CanvasRenderingContext2D, text: string, x: number, y: number, maxWidth: number, lineHeight: number) {
  const words = text.split(/\s+/); let line = ''; let currentY = y;
  for (const word of words) { const next = line ? `${line} ${word}` : word; if (context.measureText(next).width > maxWidth && line) { context.fillText(line, x, currentY); line = word; currentY += lineHeight; } else line = next; }
  if (line) context.fillText(line, x, currentY);
}

export async function exportShareImage({ message, response, template, format }: { message: string; response: string; template: ShareTemplate; format: ShareFormat }) {
  const width = 1080; const height = format === 'story' ? 1920 : 1080; const canvas = document.createElement('canvas'); canvas.width = width; canvas.height = height;
  const context = canvas.getContext('2d'); if (!context) throw new Error('Canvas indisponible');
  const palette = palettes[template]; context.fillStyle = palette.background; context.fillRect(0, 0, width, height);
  if (template === 'gradient') { const gradient = context.createLinearGradient(0, 0, width, height); gradient.addColorStop(0, '#4c1d95'); gradient.addColorStop(1, '#a855f7'); context.fillStyle = gradient; context.fillRect(0, 0, width, height); }
  const padding = format === 'story' ? 110 : 90; const centerY = height / 2;
  context.fillStyle = palette.accent; context.beginPath(); context.arc(padding + 20, padding + 20, 20, 0, Math.PI * 2); context.fill();
  context.font = '700 34px Inter, Arial, sans-serif'; context.fillStyle = palette.foreground; context.fillText('ANONYM', padding + 60, padding + 32);
  context.font = `500 ${format === 'story' ? 58 : 52}px Inter, Arial, sans-serif`; context.textAlign = 'center'; context.textBaseline = 'middle'; context.fillStyle = palette.foreground; drawWrappedText(context, `“${message}”`, width / 2, centerY - (response ? 80 : 20), width - padding * 2, format === 'story' ? 80 : 72);
  if (response) { context.font = '400 34px Inter, Arial, sans-serif'; context.fillStyle = palette.accent; drawWrappedText(context, response, width / 2, centerY + 180, width - padding * 2, 48); }
  context.font = '500 26px Inter, Arial, sans-serif'; context.fillStyle = palette.accent; context.textBaseline = 'alphabetic'; context.fillText('Message anonyme', width / 2, height - padding); context.textAlign = 'start';
  return new Promise<Blob>((resolve, reject) => canvas.toBlob((blob) => blob ? resolve(blob) : reject(new Error('Export PNG impossible')), 'image/png'));
}

export async function downloadShareImage(blob: Blob, format: ShareFormat) { const link = document.createElement('a'); link.href = URL.createObjectURL(blob); link.download = `anonym_${format}_1080x${format === 'story' ? '1920' : '1080'}.png`; link.click(); setTimeout(() => URL.revokeObjectURL(link.href), 1_000); }
