const resourceName =
  (window as any).GetParentResourceName?.() ?? "Homelands_Phone";

export const post = <T = any>(endpoint: string, data?: any): Promise<T> => {
  return new Promise<T>((resolve, reject) => {
    fetch(`https://${resourceName}/${endpoint}`, {
      method: "POST",
      body: JSON.stringify(data ? data : {}),
    })
      .then((res) => {
        if (!res.ok) {
          throw new Error(`HTTP error! status: ${res.status}`);
        }
        return res.json();
      })
      .then((result) => resolve(result as T))
      .catch((error) => {
        console.error(`Error in post request to ${endpoint}:`, error);
        reject(error);
      });
  });
};
