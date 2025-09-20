import { useEffect } from 'react';

export const useNuiEvent = (event: string, handler: (data: any) => void) => {
  useEffect(() => {
    const listener = (e: MessageEvent) => {
      if (e.data.type === event) {
        handler(e.data.data);
      }
    };

    window.addEventListener('message', listener);

    return () => {
      window.removeEventListener('message', listener);
    };
  }, [event, handler]);
};
