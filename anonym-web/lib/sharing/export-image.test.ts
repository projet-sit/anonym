import { describe, expect, it, vi } from 'vitest';
import { exportShareImage } from './export-image';

function mockCanvas() {
  const context = {
    fillStyle: '', font: '', textAlign: '', textBaseline: '',
    fillRect: vi.fn(), beginPath: vi.fn(), arc: vi.fn(), fill: vi.fn(), fillText: vi.fn(),
    measureText: vi.fn((value: string) => ({ width: value.length * 18 })),
    createLinearGradient: vi.fn(() => ({ addColorStop: vi.fn() })),
  } as unknown as CanvasRenderingContext2D;
  const canvas = { width: 0, height: 0, getContext: vi.fn(() => context), toBlob: vi.fn((callback: BlobCallback) => callback(new Blob(['png'], { type: 'image/png' }))) } as unknown as HTMLCanvasElement;
  vi.stubGlobal('document', { createElement: vi.fn(() => canvas) });
  return { canvas, context };
}

describe('exportShareImage', () => {
  it('exports a square image at 1080 by 1080', async () => {
    const { canvas } = mockCanvas();
    const blob = await exportShareImage({ message: 'Message test', response: '', template: 'minimalist', format: 'square' });
    expect(canvas.width).toBe(1080);
    expect(canvas.height).toBe(1080);
    expect(blob.type).toBe('image/png');
  });

  it('exports a story image at 1080 by 1920 without sender fields', async () => {
    const { canvas, context } = mockCanvas();
    await exportShareImage({ message: 'Message anonyme', response: 'Ma réponse', template: 'gradient', format: 'story' });
    expect(canvas.width).toBe(1080);
    expect(canvas.height).toBe(1920);
    expect(context.fillText).not.toHaveBeenCalledWith(expect.stringContaining('sender'));
  });
});
