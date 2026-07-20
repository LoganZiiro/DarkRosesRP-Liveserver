import { FC, useEffect, useState } from "react";
import { FaSearch, FaUserPlus, FaTimes } from "react-icons/fa";
import { post } from "../lib/post";
import { useCore } from "../providers/CoreProvider";
import { v4 } from "uuid";

interface IContact {
  id: string;
  name: string;
  number: string;
  favourite?: boolean;
  default?: boolean;
}

interface IContactPicker {
  isOpen: boolean;
  onClose: () => void;
  onContactSelect: (contact: IContact) => void;
  excludeDefaults?: boolean;
}

const ContactPicker: FC<IContactPicker> = ({ isOpen, onClose, onContactSelect, excludeDefaults }) => {
  const [contacts, setContacts] = useState<IContact[]>([]);
  const [filteredContacts, setFilteredContacts] = useState<IContact[]>([]);
  const [searchTerm, setSearchTerm] = useState("");
  const { locales } = useCore();

  useEffect(() => {
    if (isOpen) {
      post("getContacts").then((result: IContact[]) => {
        const list = excludeDefaults
          ? (result || []).filter((c) => !c.default)
          : result || [];
        setContacts(list);
        setFilteredContacts(list);
      });
    }
  }, [isOpen]);

  useEffect(() => {
    if (searchTerm) {
      const filtered = contacts.filter(
        (contact) =>
          contact.name.toLowerCase().includes(searchTerm.toLowerCase()) ||
          contact.number.includes(searchTerm)
      );
      setFilteredContacts(filtered);
    } else {
      setFilteredContacts(contacts);
    }
  }, [searchTerm, contacts]);

  const handleContactSelect = (contact: IContact) => {
    onContactSelect(contact);
    onClose();
  };

  if (!isOpen) return null;

  return (
    <div className="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center z-50">
      <div className="bg-zinc-800 dark:bg-zinc-800 rounded-lg w-96 max-h-[80vh] flex flex-col border border-white border-opacity-10">
        <div className="flex items-center justify-between p-4 border-b border-white border-opacity-10">
          <h3 className="text-lg font-semibold text-white">
            Kontakt auswählen
          </h3>
          <button
            onClick={onClose}
            className="text-gray-400 hover:text-white"
          >
            <FaTimes />
          </button>
        </div>

        <div className="p-4">
          <div className="relative mb-4">
            <FaSearch className="absolute left-3 top-1/2 transform -translate-y-1/2 text-gray-400" />
            <input
              type="text"
              placeholder="Kontakte suchen..."
              value={searchTerm}
              onChange={(e) => setSearchTerm(e.target.value)}
              className="w-full pl-10 pr-4 py-2 border border-white border-opacity-10 rounded-lg bg-black bg-opacity-5 text-white placeholder-gray-400 focus:ring-2 focus:ring-white focus:ring-opacity-20 focus:border-transparent"
            />
          </div>

          <div className="max-h-64 overflow-y-auto">
            {filteredContacts.length > 0 ? (
              filteredContacts.map((contact) => (
                <div
                  key={contact.id}
                  onClick={() => handleContactSelect(contact)}
                  className="flex items-center justify-between p-3 hover:bg-white hover:bg-opacity-5 cursor-pointer rounded-lg transition-colors"
                >
                  <div className="flex items-center">
                    <div className="w-10 h-10 bg-white bg-opacity-10 rounded-full flex items-center justify-center text-white font-semibold border border-white border-opacity-10">
                      {contact.name.charAt(0).toUpperCase()}
                    </div>
                    <div className="ml-3">
                      <p className="text-white font-medium">
                        {contact.name}
                      </p>
                      <p className="text-gray-400 text-sm">
                        {contact.number}
                      </p>
                    </div>
                  </div>
                  <FaUserPlus className="text-gray-400" />
                </div>
              ))
            ) : (
              <div className="text-center py-8 text-gray-400">
                Keine Kontakte gefunden
              </div>
            )}
          </div>
        </div>
      </div>
    </div>
  );
};

export default ContactPicker;
