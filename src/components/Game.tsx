import { useEffect, useState } from 'react';
import PengineClient from '../services/PengineClient';
import Board from './Board';
import { delay } from './util';
import styles from './Game.module.css';
import { CellContent, Grid, Objectives, EffectTerm, EffectInfoTerm, colorToCss } from './model';
import { useHistory } from './helpers';

// Claves que NO son colores jugables y no deben aparecer como objetivos
const NON_COLOR_KEYS: CellContent[] = ['-'];

function Game() {
  const [pengine, setPengine] = useState<any>(null);
  const [grid, setGrid] = useState<Grid | null>(null);
  const [numOfColumns, setNumOfColumns] = useState<number | null>(null);
  const [moves, setMoves] = useState<number | null>(null);
  const [objectives, setObjectives] = useState<Objectives>({});
  const [path, setPath] = useState<number[]>([]);
  const [waiting, setWaiting] = useState(false);
  const [levelId, setLevelId] = useState<number | null>(null);
  const [gameStatus, setGameStatus] = useState<'playing' | 'won' | 'lost'>('playing');

  const { grid: historyGrid, objectives: historyObjectives } = useHistory({ grid: grid!, objectives, waiting });

  useEffect(() => { connectToPenginesServer(); }, []);

  async function connectToPenginesServer() {
    setPengine(await PengineClient.create());
  }

  useEffect(() => {
    if (pengine && levelId !== null) initGame();
  }, [pengine, levelId]);

  useEffect(() => {
  // Si no hay grilla o el juego ya terminó, no hacemos nada
  if (!grid || gameStatus !== 'playing') return;

  // 1. ¿Ganó? (Verificamos si todos los valores en el objeto objectives son 0)
  const isWin = Object.values(objectives).every(val => val === 0);
  if (isWin) {
    setGameStatus('won');
    return;
  }

  // 2. ¿Perdió? (Llegó a 0 movimientos, ya se procesaron los efectos, y no ganó)
  // Chequeamos !waiting para asegurarnos de que Prolog haya terminado de animar la última jugada.
  if (moves === 0 && !isWin && !waiting) {
    setGameStatus('lost');
  }
}, [objectives, moves, grid, gameStatus, waiting]);

  async function initGame() {
    const queryS = `level(nivel${levelId}, Grid, NumOfColumns, Goals, Moves)`;
    const response = await pengine!.query(queryS);
    if (!response) { setLevelId(null); return; }
    setGrid(response['Grid']);
    setNumOfColumns(response['NumOfColumns']);
    setMoves(response['Moves']);
    const objectives: Objectives = {};
    response['Goals'].forEach(([block, value]: [CellContent, number]) => {
      objectives[block] = value;
    });
    setObjectives(objectives);
    setGameStatus('playing');
  }

  function onPathChange(newPath: number[]) {
    if (waiting || moves === 0) return;
    setPath(newPath);
  }

  async function onPathDone() {
    const gridS = JSON.stringify(grid).replaceAll('"', '');
    const pathS = JSON.stringify(path);
    const queryS = "connect(" + gridS + "," + numOfColumns + "," + pathS + ", Effects)";
    setWaiting(true);
    const response = await pengine.query(queryS);
    setPath([]);
    if (response) {
      setMoves(prev => {
        const next = (prev ?? 0) - 1;
        return next < 0 ? 0 : next;
      });
      animateEffects(response['Effects']);
    } else {
      setWaiting(false);
    }
  }

  async function animateEffects(effects: EffectTerm[]) {
    for (let i = 0; i < effects.length; i++) {
      applyEffect(effects[i]);
      if (i < effects.length - 1) {
        await delay(500);
      }
    }
    setWaiting(false);
  }

  function applyEffect(effect: EffectTerm) {
    const [effectGrid, effectInfo] = effect.args;
    setGrid(effectGrid);
    effectInfo.forEach((effectInfoItem: EffectInfoTerm) => {
      const { functor, args } = effectInfoItem;
      if (functor === 'achieved') {
        setObjectives(prev => {
          const newObjectives = { ...prev };
          args[0].forEach(([block, value]: [CellContent, number]) => {
            if (newObjectives[block] === undefined) return;
            newObjectives[block] = Math.max(newObjectives[block]! - value, 0);
          });
          return newObjectives;
        });
      }
    });
  }

  if (!pengine) return null;

  // ── Selección de nivel ───────────────────────────────
  if (levelId === null) {
    return (
      <div className={styles.levelSelect}>
        <h2 className={styles.levelTitle}>Two Dots</h2>
        <p className={styles.levelSubtitle}>Elegí un nivel</p>
        <div className={styles.levelGrid}>
          {[1, 2, 3, 4, 5].map(n => (
            <button key={n} className={styles.levelBtn} onClick={() => setLevelId(n)}>
              <span className={styles.levelNumber}>{n}</span>
              <span className={styles.levelLabel}>Nivel</span>
            </button>
          ))}
        </div>
      </div>
    );
  }

  if (grid === null) return null;

  const displayObjectives = historyObjectives ?? objectives;

  // Filtrar claves que no son colores jugables
  const visibleObjectives = Object.entries(displayObjectives).filter(
    ([key]) => !NON_COLOR_KEYS.includes(key as CellContent)
  );

  // ── Juego ────────────────────────────────────────────
  return (
    <div className={styles.game}>
      <div className={styles.header}>

        <div className={styles.statPill}>
          <span className={styles.statLabel}>Moves</span>
          <span className={styles.statValue}>{moves}</span>
        </div>

        <div className={styles.objectives}>
          {visibleObjectives.map(([key, value]) => (
            <div
              key={key}
              className={`${styles.objectiveItem} ${value === 0 ? styles.objectiveDone : ''}`}
            >
              <div
                className={styles.objectiveDot}
                style={{ 
                  // Si es agua, forzamos un color celeste. Si es color, usa la función normal.
                  backgroundColor: key === '~' ? '#4fc3f7' : colorToCss(key as CellContent),
                  // Hacemos que el agua se vea como un cuadradito para diferenciarla de los puntos
                  borderRadius: key === '~' ? '4px' : '50%',
                  display: 'flex',
                  alignItems: 'center',
                  justifyContent: 'center',
                  fontSize: '14px'
                }}
              >
                {key === '~' ? '💧' : ''}
              </div>
              <span className={styles.objectiveCount}>{value}</span>
            </div>
          ))}
        </div>

        <button
          className={styles.btnBack}
          onClick={() => { setLevelId(null); setGrid(null); }}
        >
          Volver
        </button>
      </div>

      {/* --- CARTEL DE VICTORIA / DERROTA --- */}
      {gameStatus !== 'playing' && (
        <div style={{
          position: 'absolute', top: '50%', left: '50%', transform: 'translate(-50%, -50%)',
          backgroundColor: 'rgba(0,0,0,0.8)', color: 'white', padding: '40px', 
          borderRadius: '10px', zIndex: 10, textAlign: 'center'
        }}>
          <h2>{gameStatus === 'won' ? '¡Nivel Completado!' : '¡Sin movimientos!'}</h2>
          <button style={{ padding: '10px 20px', fontSize: '18px', marginTop: '20px' }} 
                  onClick={() => { setLevelId(null); setGrid(null); }}>
            Volver al menú
          </button>
        </div>
      )}

      <Board
        grid={historyGrid ?? grid}
        numOfColumns={numOfColumns!}
        path={path}
        onPathChange={onPathChange}
        onDone={onPathDone}
        // Si el juego terminó, bloqueamos el tablero pasándole readonly=true
        readonly={waiting || historyGrid !== undefined || gameStatus !== 'playing'}
      />
    </div>
  );
}

export default Game;