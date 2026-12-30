// Pure rules of the stage strip: Docs/estado.md in, short texts out. No Claude Code calls here.

/** Used when the file has no list. Older games have another order, so the list of the file wins. */
export const STAGES = ['Preparar', 'Idea', 'Primera sala', 'Diseño', 'Ampliar', 'Publicar'] as const
const LEVELS = 5

export type Progress = {
  readonly game: string
  /** 1 to 6. */
  readonly stage: number
  readonly names: readonly string[]
  /** Such as "1 de 5, súper simple", or '' in older games. */
  readonly level: string
  readonly done: readonly boolean[]
  readonly doing: string
  readonly waiting: string
  readonly isBusy: boolean
}

const MAX_TEXT = 110

/** One plain line: no control characters, no Markdown marks, not too long. */
function clean(text: string): string {
  const plain = text
    // eslint-disable-next-line no-control-regex
    .replace(/[\u0000-\u001f\u007f-\u009f\u200b-\u200f\u202a-\u202e\u2066-\u2069]/g, ' ')
    .replace(/[`*]/g, '')
    .replace(/\s+/g, ' ')
    .trim()
    .replace(/\.$/, '')
  const letters = Array.from(plain)
  return letters.length <= MAX_TEXT ? plain : letters.slice(0, MAX_TEXT - 1).join('').trimEnd() + '…'
}

function field(text: string, name: string): string {
  const found = new RegExp(`^[ \\t]*[-*][ \\t]*${name}[ \\t]*:(.*)$`, 'im').exec(text)
  return found === null ? '' : clean(found[1] ?? '')
}

const isNothing = (value: string) => value === '' || /^(nada|ningun[oa])\b|^no$/i.test(value)

/** What the file says, or null when it is not the state of a game. */
export function readProgress(source: string): Progress | null {
  const text = source.replace(/^\uFEFF/, '').replace(/\r\n?/g, '\n')
  const title = /^#[ \t]+Estado de[ \t]+(.+)$/im.exec(text)
  // The template itself still has its placeholder: it is not a game.
  if (title === null || title[1]!.includes('__GAME_NAME__')) return null

  const done = STAGES.map((_, i) => new RegExp(`^[ \\t]*[-*][ \\t]*\\[[xX]\\][ \\t]*${i + 1}\\.`, 'm').test(text))
  const names = STAGES.map((name, i) => {
    const found = new RegExp(`^[ \\t]*[-*][ \\t]*\\[[ xX]\\][ \\t]*${i + 1}\\.(.*)$`, 'm').exec(text)
    return clean(found?.[1] ?? '').replace(/ jugable$/, '') || name
  })
  const hasList = /^[ \t]*[-*][ \t]*\[[ xX]\][ \t]*[1-6]\./m.test(text)
  const written = /^([1-6])(?!\d)/.exec(field(text, 'Etapa'))
  if (written === null && !hasList) return null
  const firstOpen = done.indexOf(false)
  const stage = written !== null ? Number(written[1]) : firstOpen < 0 ? STAGES.length : firstOpen + 1

  const level = /^([1-5])[.)]?\s*(.*)$/.exec(field(text, 'Nivel'))
  const waiting = field(text, 'Esperando a la persona')
  return {
    game: clean(title[1]!),
    stage,
    names,
    level: level === null ? '' : `${level[1]} de ${LEVELS}${level[2] === '' ? '' : `, ${level[2]!.toLowerCase()}`}`,
    done,
    doing: field(text, 'Paso actual'),
    waiting: isNothing(waiting) ? '' : waiting,
    isBusy: !isNothing(field(text, 'Orden en curso')),
  }
}

/** The six stages in one row, or '' when they do not fit. Marks are letters, so colour is never needed. */
export function stageMarks(progress: Progress, columns: number): readonly string[] {
  const mark = (i: number) => (i + 1 === progress.stage && !progress.done[i] ? '[>]' : progress.done[i] ? '[x]' : '[ ]')
  const long = progress.names.map((name, i) => `${mark(i)} ${name}`)
  const short = progress.names.map((name, i) => `${mark(i)}${i + 1}${i + 1 === progress.stage ? ` ${name}` : ''}`)
  const width = (cells: readonly string[]) => cells.join(' ').length
  return width(long) <= columns ? long : width(short) <= columns ? short : []
}

/** Where the game is and whose turn it is. */
export function turnLine(progress: Progress, isWorking: boolean, isOnlyGame: boolean): string {
  const place = `${isOnlyGame ? '' : `${progress.game}. `}${progress.level === '' ? '' : `Nivel ${progress.level}. `}Etapa ${progress.stage} de ${STAGES.length}.`
  if (isWorking) return `${place} Claude está trabajando${progress.doing === '' ? '' : `: ${progress.doing}`}.`
  if (progress.waiting !== '') return `${place} Te toca a ti: ${progress.waiting}.`
  if (progress.isBusy) return `${place} Hay un trabajo en marcha. Si no avanza, escribe "sigue".`
  if (progress.done.every(Boolean)) return `${place} Las seis etapas están terminadas.`
  return `${place} Escribe "sigue" para continuar.`
}
