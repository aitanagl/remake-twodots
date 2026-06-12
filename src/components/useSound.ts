import { useCallback } from "react";

export const useSound = () => {
  const playSound = useCallback((soundName: "bomba_explota" | "punto_desaparece" | "punto_cae") => {
    const audio = new Audio(`/sounds/${soundName}.wav`);
    
    audio.volume = 0.6; 
    
    audio.play().catch((err) => {
      console.warn("El navegador bloqueó la reproducción de audio: ", err);
    });
  }, []);

  return { playSound };
};