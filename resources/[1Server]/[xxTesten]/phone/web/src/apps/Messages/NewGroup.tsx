import { FC, useEffect, useState } from "react";
import { FaArrowLeft, FaCheck, FaPlus, FaSearch, FaTimes, FaUsers } from "react-icons/fa";
import AppTemplate, { Splitter } from "../../components/AppTemplate";
import Avatar from "../../components/Avatar";
import { IPageElement } from "../../components/Pages";
import { post } from "../../lib/post";

const NewGroupPage: FC<IPageElement> = ({ setPage }) => {
  const [contacts, setContacts] = useState<any[]>([]);
  const [search, setSearch] = useState("");
  const [name, setName] = useState("");
  const [selected, setSelected] = useState<any[]>([]); // { number, name }
  const [manualNumber, setManualNumber] = useState("");
  const [error, setError] = useState<string | null>(null);
  const [creating, setCreating] = useState(false);

  useEffect(() => {
    // Standard-Kontakte (Leitstelle/Gewerbe) sind in Gruppen nicht erlaubt
    post("getContacts").then((contacts: any) =>
      setContacts((contacts || []).filter((c: any) => !c.default))
    );
  }, []);

  const isSelected = (number: string) =>
    selected.some((s) => s.number === number);

  const toggle = (contact: any) => {
    setSelected((sel) =>
      sel.some((s) => s.number === contact.number)
        ? sel.filter((s) => s.number !== contact.number)
        : [...sel, { number: contact.number, name: contact.name }]
    );
  };

  const addManual = (e: any) => {
    e.preventDefault();
    const number = manualNumber.trim();
    if (number.length > 0 && !isSelected(number)) {
      setSelected((sel) => [...sel, { number, name: number }]);
    }
    setManualNumber("");
  };

  const create = () => {
    if (!name.trim() || creating) return;

    setCreating(true);
    setError(null);
    post("createGroup", {
      name: name.trim(),
      members: selected.map((s) => s.number),
    }).then((res: any) => {
      setCreating(false);
      if (res?.error) {
        setError(res.error);
        return;
      }
      setPage("chat", { group: res.id });
    });
  };

  const term = search.toLowerCase();
  const filtered = term
    ? contacts.filter(
        (c: any) =>
          c.name.toLowerCase().includes(term) || c.number.includes(term)
      )
    : contacts;

  return (
    <AppTemplate className="pt-10 pb-10 flex flex-col px-4">
      <div className="flex items-center gap-2 mb-3">
        <button onClick={() => setPage("main")} className="back-btn flex-none">
          <FaArrowLeft />
        </button>
        <h1 className="text-xl font-bold">Neue Gruppe</h1>
      </div>

      <div className="flex items-center gap-2 mb-2">
        <div className="w-10 h-10 flex-none rounded-full bg-gradient-to-br from-emerald-400 to-teal-600 text-white flex items-center justify-center">
          <FaUsers />
        </div>
        <input
          className="input"
          placeholder="Gruppenname"
          value={name}
          maxLength={40}
          onChange={(e) => setName(e.target.value)}
        />
      </div>

      {error && (
        <div className="mb-2 text-center text-[13px] text-red-500 bg-red-500 bg-opacity-10 rounded-md p-2">
          {error}
        </div>
      )}

      {selected.length > 0 && (
        <div className="flex flex-wrap gap-1 mb-2">
          {selected.map((s) => (
            <span
              key={s.number}
              onClick={() =>
                setSelected((sel) => sel.filter((x) => x.number !== s.number))
              }
              className="flex items-center gap-1 cursor-pointer text-[12px] font-medium px-2 py-1 rounded-full bg-emerald-500 bg-opacity-20 text-emerald-500"
            >
              {s.name} <FaTimes className="opacity-70" />
            </span>
          ))}
        </div>
      )}

      <form onSubmit={addManual} className="flex gap-1 mb-2">
        <input
          className="input"
          placeholder="Nummer manuell hinzufügen"
          value={manualNumber}
          onChange={(e) => setManualNumber(e.target.value)}
        />
        <button type="submit" className="btn !w-fit">
          <FaPlus />
        </button>
      </form>

      <div className="relative mb-1">
        <FaSearch className="absolute left-3 top-1/2 -translate-y-1/2 text-xs opacity-40" />
        <input
          className="input !rounded-full !pl-8"
          placeholder="Kontakte suchen..."
          value={search}
          onChange={(e) => setSearch(e.target.value)}
        />
      </div>

      <div className="flex flex-col gap-0.5 overflow-auto scrollbar-hide flex-1">
        {filtered.length > 0 ? (
          filtered.map((contact: any) => (
            <div
              key={contact.id || contact.number}
              onClick={() => toggle(contact)}
              className="flex items-center gap-2 p-1.5 rounded-lg cursor-pointer hover:bg-black hover:bg-opacity-5 dark:hover:bg-white dark:hover:bg-opacity-5"
            >
              <Avatar
                className="flex-none !w-9 !h-9 !text-xs"
                name={!parseInt(contact.name) ? contact.name : undefined}
                avatar={contact.profile}
              />
              <div className="flex-1 overflow-hidden">
                <p className="text-[14px] font-medium text-ellipsis overflow-hidden whitespace-nowrap">
                  {contact.name}
                </p>
                <p className="text-[11px] opacity-50">{contact.number}</p>
              </div>
              <div
                className={`w-5 h-5 flex-none rounded-full flex items-center justify-center text-[10px] text-white transition-colors ${
                  isSelected(contact.number)
                    ? "bg-emerald-500"
                    : "border border-black dark:border-white border-opacity-30 dark:border-opacity-30"
                }`}
              >
                {isSelected(contact.number) && <FaCheck />}
              </div>
            </div>
          ))
        ) : (
          <div className="text-center mt-4 opacity-50 text-sm">
            Keine Kontakte gefunden
          </div>
        )}
      </div>

      <Splitter />

      <button
        onClick={create}
        disabled={!name.trim() || creating}
        className="btn-2 bg-emerald-500 text-white disabled:opacity-50 disabled:cursor-not-allowed mb-4"
      >
        Gruppe erstellen{" "}
        {selected.length > 0 && `(${selected.length + 1} Mitglieder)`}
      </button>
    </AppTemplate>
  );
};

export default NewGroupPage;
