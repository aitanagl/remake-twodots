import { CellContent, colorToCss } from "./model";
import styles from "./Cell.module.css";


interface CellProps {
    value: CellContent[];
    onMouseEnter: () => void;
    onMouseDown: () => void;
}

function Cell({ value, onMouseEnter, onMouseDown }: CellProps) {

    const content = value.map((cellContent, i) => {
        switch (cellContent) {
            case "~": return <div className={styles.water} key={i} />;
            case "-": return <div className={styles.empty} key={i} />;
            default: {
                const esBomba = cellContent === "bomba";

                return (
                <button
                    className={styles.color}
                    onMouseDown={onMouseDown}
                    onMouseEnter={onMouseEnter}
                    key={i}
                    data-item={esBomba ? "bomba" : "normal"}
                >
                    
                    <div 
                        key={cellContent}
                        style={esBomba ? {} : { backgroundColor: colorToCss(cellContent) }} 
                    />
                    </button>
                );
            }
        }
    });


    return (
        <div className={styles.cell}>
            {content}
        </div>
    );
}

export default Cell;