import { useEffect, useState } from 'react';
import PengineClient from '../services/PengineClient';
import Board from './Board';
import { delay } from './util';
import styles from './Game.module.css';
import { CellContent, Grid, Objectives, EffectTerm, EffectInfoTerm } from './model';
import { useHistory } from './helpers';

function Game() {
  // State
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

  useEffect(() => {
    connectToPenginesServer();
  }, []);

  async function connectToPenginesServer() {
    setPengine(await PengineClient.create());
  }

  useEffect(() => {
    if (pengine && levelId !== null) {
      initGame();
    }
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
    if (!response) {
      console.log("Nivel no encontrado");
      setLevelId(null);
      return;
    }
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
    // No effect if waiting.
    if (waiting || moves === 0) {
      return;
    }
    setPath(newPath);
    console.log(JSON.stringify(newPath));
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
      })
      //setMoves(moves! - 1);
      animateEffects(response['Effects']);
    } else {
      console.log("Prolog query failed");
      setWaiting(false);
    }
  }

  async function animateEffects(effects: EffectTerm[]) {
    for (let i = 0; i < effects.length; i++) {
      applyEffect(effects[i]);
      if (i < effects.length - 1) {
        await delay(1000);
      }
    }
    setWaiting(false);
  }

  function applyEffect(effect: EffectTerm) {
    const [effectGrid, effectInfo] = effect.args;
    setGrid(effectGrid);
    effectInfo.forEach((effectInfoItem: EffectInfoTerm) => {
      const { functor, args } = effectInfoItem;
      switch (functor) {
        case 'achieved':
          setObjectives(prev => {
            const newObjectives = { ...prev };
            args[0].forEach(([block, value]: [CellContent, number]) => {
              if (newObjectives[block] === undefined) return;
              newObjectives[block] = Math.max(newObjectives[block]! - value, 0);
            });
            return newObjectives;
          });
          break;
        default:
          break;
      }
    });
  }

  if (!pengine) return null;

  if (levelId === null) {
    return (
      <div className={styles.game}>
        <h2>Seleccioná un nivel</h2>
        <div>
          <button onClick={() => setLevelId(1)}>Nivel 1</button>
          <button onClick={() => setLevelId(2)}>Nivel 2</button>
          <button onClick={() => setLevelId(3)}>Nivel 3</button>
        </div>
      </div>
    );
  }

  if (grid === null) return null;

  return (
    <div className={styles.game}>
      <div className={styles.header}>
        <div>{`Moves ${moves}`}</div>
        <div>
          {Object.entries(historyObjectives ?? objectives).map(([key, value]) => `${key} ${value}`).join(' | ')}
        </div>
        <button onClick={() => { setLevelId(null); setGrid(null); }}>Volver</button>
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