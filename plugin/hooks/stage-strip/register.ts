import type { EngineInterface, Register } from 'claude-code'

import { readProgress, stageMarks, turnLine } from './progress'
import type { Progress } from './progress'

// Draws the six stages above the prompt. Docs/estado.md is the only source: nothing is stored here but the last reading.

const LOOK_EVERY_MS = 3000
const MAX_BYTES = 64 * 1024
const MAX_PARENTS = 12
const MAX_GAMES = 50

type Reading = { readonly progress: Progress; readonly isOnlyGame: boolean }

const join = (folder: string, rest: string) => `${folder.replace(/[\\/]+$/, '')}/${rest}`

function parents(folder: string): string[] {
  const found: string[] = []
  let current = folder.replace(/\\/g, '/').replace(/\/+$/, '')
  while (current !== '' && found.length < MAX_PARENTS) {
    found.push(/^[A-Za-z]:$/.test(current) ? `${current}/` : current)
    const cut = current.lastIndexOf('/')
    if (cut < 0) break
    current = current.slice(0, cut)
  }
  return found
}

async function stateOf($: EngineInterface, game: string): Promise<{ progress: Progress; changedAt: number } | null> {
  try {
    const path = join(game, 'Docs/estado.md')
    const stat = await $.fs.stat(path)
    if (stat.kind !== 'file' || stat.size > MAX_BYTES) return null
    const progress = readProgress(await $.fs.read(path))
    return progress === null ? null : { progress, changedAt: stat.mtimeMs }
  } catch {
    return null
  }
}

/** The game that holds the folder, or the one changed last in the course folder. */
async function look($: EngineInterface): Promise<Reading | null> {
  for (const folder of parents(await $.session.cwd())) {
    const own = await stateOf($, folder)
    if (own !== null) return { progress: own.progress, isOnlyGame: true }

    // Same rule as Find-Course in scripts/course.ps1.
    const isCourse = await $.fs.exists(join(folder, 'trabajo/.xerogames')).catch(() => false)
    if (!isCourse) continue
    const entries = await $.fs.list(join(folder, 'trabajo')).catch(() => [])
    const names = entries.filter(entry => entry.kind === 'dir').slice(0, MAX_GAMES).map(entry => entry.name)
    const read = await Promise.all(names.map(name => stateOf($, join(folder, `trabajo/${name}`))))
    const games = read.flatMap(game => (game === null ? [] : [game]))
    games.sort((a, b) => b.changedAt - a.changedAt)
    return games[0] === undefined ? null : { progress: games[0].progress, isOnlyGame: games.length === 1 }
  }
  return null
}

let reading: Reading | null = null
let isWatching = false

/** True when there is something new to draw. A reading that fails counts as "no game". */
async function refresh($: EngineInterface): Promise<boolean> {
  const latest = await look($).catch(() => null)
  const isNew = JSON.stringify(latest) !== JSON.stringify(reading)
  reading = latest
  return isNew
}

export const register: Register = on => {
  on('ui.render', { component: 'AbovePrompt' }, async ($, e, next) => {
    // The first drawing starts the watch, so a session that draws nothing never reads the disk.
    if (!isWatching) {
      isWatching = true
      await refresh($)
      $.clock.every(LOOK_EVERY_MS, async () => {
        if (await refresh($)) $.ui.invalidate('ui.render')
      })
    }
    if (reading === null || e.props.hasSurvey) return next(e)

    const { progress, isOnlyGame } = reading
    const { Box, Text } = $.ui.resolve(e)
    const marks = e.props.maxRows >= 3 ? stageMarks(progress, e.props.bodyColumns) : []
    const line = Text({ wrap: 'wrap', children: [turnLine(progress, e.props.isWorking, isOnlyGame)] })
    if (marks.length === 0) return line
    return Box({
      flexDirection: 'column',
      children: [
        Box({
          key: 'stages',
          flexDirection: 'row',
          columnGap: 1,
          children: marks.map((mark, i) =>
            i + 1 === progress.stage ? Text({ bold: true, children: [mark] }) : Text({ dimColor: true, children: [mark] }),
          ),
        }),
        line,
      ],
    })
  })
}
