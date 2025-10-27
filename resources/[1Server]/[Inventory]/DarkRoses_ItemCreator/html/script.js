let itemsContent = "";
let parsedItems = {};
let currentEditingItem = null;
let availableImages = [];

// Initialisierung
document.addEventListener('DOMContentLoaded', function() {
    initializeEventListeners();
});

function initializeEventListeners() {
    // Buttons
    document.getElementById('addItemBtn').addEventListener('click', openAddItemModal);
    document.getElementById('saveBtn').addEventListener('click', saveItems);
    document.getElementById('reloadBtn').addEventListener('click', reloadItems);
    document.getElementById('closeBtn').addEventListener('click', closeMenu);
    
    // Modal
    document.getElementById('closeModalBtn').addEventListener('click', closeModal);
    document.getElementById('cancelBtn').addEventListener('click', closeModal);
    
    // Form submit
    document.getElementById('itemForm').addEventListener('submit', handleFormSubmit);
    
    // Search
    document.getElementById('searchInput').addEventListener('input', handleSearch);
    
    // Bild-Vorschau
    document.getElementById('itemImage').addEventListener('input', updateImagePreview);
}

// NUI Messages vom FiveM Client
window.addEventListener('message', function(event) {
    const data = event.data;
    
    switch(data.action) {
        case 'openMenu':
            document.body.style.display = 'block';
            fetch('https://darkroses_itemcreator/getItems');
            break;
            
        case 'closeMenu':
            document.body.style.display = 'none';
            break;
            
        case 'updateItems':
            itemsContent = data.items;
            console.log("Items received, content length:", itemsContent ? itemsContent.length : 0);
            parseItems(data.items);
            break;
            
        case 'saveSuccess':
            showNotification('Items erfolgreich gespeichert!', 'success');
            closeModal();
            // KEIN reload mehr! itemsContent soll erhalten bleiben
            // fetch('https://darkroses_itemcreator/getItems');
            break;
            
        case 'notify':
            showNotification(data.message, data.type);
            break;
    }
});

// Items laden
function reloadItems() {
    showNotification('Lade Items...', 'warning');
    fetch('https://darkroses_itemcreator/getItems');
}

function parseItems(content) {
    if (!content) return;
    
    // Extrahiere Items aus itemsData = { ... }
    const itemsMatch = content.match(/itemsData\s*=\s*\{([\s\S]*)\}/);
    if (!itemsMatch) {
        console.error('Could not parse items');
        return;
    }
    
    const itemsBody = itemsMatch[1];
    const itemRegex = /(\w+)\s*=\s*\{([^}]+)\}/g;
    
    parsedItems = {};
    let match;
    
    while ((match = itemRegex.exec(itemsBody)) !== null) {
        const key = match[1];
        const itemContent = match[2];
        
        // Parse item properties
        const item = {};
        const props = [
            'name', 'label', 'clothe', 'weight', 'type', 'image', 'rareName', 
            'unique', 'useable', 'shouldClose', 'description'
        ];
        
        props.forEach(prop => {
            const regex = new RegExp(`${prop}\\s*=\\s*([^,}]+)`, 'g');
            const propMatch = regex.exec(itemContent);
            if (propMatch) {
                let value = propMatch[1].trim().replace(/['"]/g, '');
                if (value === 'true') value = true;
                else if (value === 'false') value = false;
                else if (!isNaN(value) && value !== '') value = parseFloat(value);
                item[prop] = value;
            }
        });
        
        // Parse client settings
        const clientMatch = itemContent.match(/client\s*=\s*\{([^}]+)\}/);
        if (clientMatch) {
            item.client = {};
            const clientContent = clientMatch[1];
            
            // Export
            const exportMatch = clientContent.match(/export\s*=\s*['"]([^'"]+)['"]/);
            if (exportMatch) {
                item.client.export = exportMatch[1];
            }
        }
        
        parsedItems[key] = item;
    }
    
    renderItems();
}

// Items rendern
function renderItems(filteredItems = null) {
    const container = document.getElementById('itemsContainer');
    const itemsToRender = filteredItems || parsedItems;
    
    if (Object.keys(itemsToRender).length === 0) {
        container.innerHTML = `
            <div class="empty-state">
                <h2>Keine Items gefunden</h2>
                <p>Klicke auf "Neues Item" um ein Item hinzuzufügen</p>
            </div>
        `;
        return;
    }
    
    container.innerHTML = '';
    
    // Sort items alphabetically
    const sortedKeys = Object.keys(itemsToRender).sort();
    
    for (const key of sortedKeys) {
        const item = itemsToRender[key];
        const itemCard = createItemCard(key, item);
        container.appendChild(itemCard);
    }
}

function createItemCard(key, item) {
    const card = document.createElement('div');
    card.className = 'item-card';
    
    const imageName = item.image || 'default.webp';
    // Lade Bilder von der inventory_images Resource
    const imageHtml = `
        <img src="nui://inventory_images/images/${imageName}" 
             alt="${item.label}" 
             class="item-image"
             onerror="this.style.display='none'">
    `;
    
    const name = item.name || key;
    const description = item.description ? item.description.substring(0, 100) + (item.description.length > 100 ? '...' : '') : '';
    
    card.innerHTML = `
        <div class="item-header">
            <div>
                <div class="item-name">${key}</div>
                <div class="item-label">${item.label || 'Kein Label'}</div>
            </div>
            <span class="item-badge">${item.type || 'item'}</span>
        </div>
        ${imageHtml}
        <div class="item-info">
            <span>⚖️ ${item.weight || 'N/A'}g</span>
            ${item.unique ? '<span>🔒 Unique</span>' : ''}
            ${item.useable ? '<span>✅ Verwendbar</span>' : ''}
            ${item.clothe ? '<span>👕 Kleidung</span>' : ''}
        </div>
        ${description ? `<p style="margin: 10px 0; color: #666;">${description}</p>` : ''}
        <div class="item-actions">
            <button class="btn btn-small btn-edit" onclick="editItem('${key}')">✏️ Bearbeiten</button>
            <button class="btn btn-small btn-delete" onclick="deleteItem('${key}')">🗑️ Löschen</button>
        </div>
    `;
    
    return card;
}

// Neue Items
function openAddItemModal() {
    currentEditingItem = null;
    document.getElementById('modalTitle').textContent = 'Neues Item';
    document.getElementById('itemForm').reset();
    document.getElementById('itemModal').style.display = 'block';
}

function editItem(key) {
    currentEditingItem = key;
    const item = parsedItems[key];
    
    document.getElementById('modalTitle').textContent = `Item bearbeiten: ${key}`;
    document.getElementById('itemKey').value = key;
    document.getElementById('itemKey').disabled = true;
    document.getElementById('itemLabel').value = item.label || '';
    document.getElementById('itemWeight').value = item.weight || '';
    document.getElementById('itemType').value = item.type || 'item';
    document.getElementById('itemImage').value = item.image || '';
    document.getElementById('itemDescription').value = item.description || '';
    document.getElementById('itemUnique').checked = item.unique !== false;
    document.getElementById('itemUseable').checked = item.useable !== false;
    document.getElementById('itemShouldClose').checked = item.shouldClose || false;
    document.getElementById('itemClothe').checked = item.clothe || false;
    
    // Client Settings
    document.getElementById('itemClientExport').value = item.client?.export || '';
    
    updateImagePreview();
    document.getElementById('itemModal').style.display = 'block';
}

function deleteItem(key) {
    if (confirm(`Möchtest du das Item "${key}" wirklich löschen?`)) {
        delete parsedItems[key];
        renderItems();
        showNotification('Item gelöscht!', 'success');
    }
}

function handleFormSubmit(e) {
    e.preventDefault();
    
    const itemKey = document.getElementById('itemKey').value.trim();
    if (!itemKey) {
        showNotification('Bitte gebe einen Item-Key ein!', 'error');
        return;
    }
    
    console.log("Current itemsContent length:", itemsContent ? itemsContent.length : 0);
    
    // Prüfe ob Item bereits existiert
    if (parsedItems[itemKey] && !currentEditingItem) {
        showNotification('Ein Item mit diesem Key existiert bereits!', 'error');
        return;
    }
    
    const itemLabel = document.getElementById('itemLabel').value.trim();
    const itemWeight = parseInt(document.getElementById('itemWeight').value) || 0;
    const itemType = document.getElementById('itemType').value;
    const itemImage = document.getElementById('itemImage').value.trim();
    const itemDescription = document.getElementById('itemDescription').value.trim();
    
    // Basis Item
    let item = `    ${itemKey} = { name = '${itemKey}', label = '${itemLabel}', `;
    
    if (document.getElementById('itemClothe').checked) {
        item += `clothe = true, `;
    }
    
    item += `weight = ${itemWeight}, type = '${itemType}', `;
    
    if (itemImage) {
        item += `image = '${itemImage}', `;
    }
    
    item += `rareName = "common", unique = ${document.getElementById('itemUnique').checked}, `;
    item += `useable = ${document.getElementById('itemUseable').checked}, `;
    item += `shouldClose = ${document.getElementById('itemShouldClose').checked}, `;
    item += `description = '${itemDescription}'`;
    
    // Client Settings
    const clientExport = document.getElementById('itemClientExport').value.trim();
    if (clientExport) {
        item += `, client = { export = '${clientExport}' }`;
    }
    
    item += ` }, --`;
    
    // Füge neues Item zum itemsContent hinzu
    const lines = itemsContent.split('\n');
    console.log("Current itemsContent length:", itemsContent.length);
    console.log("Searching for closing brace in", lines.length, "lines");
    
    let found = false;
    // Suche die Zeile mit dem letzten Item (vor der schließenden Klammer von itemsData)
    for (let i = lines.length - 1; i >= 0; i--) {
        const line = lines[i].trim();
        if (line === '}' && i > 5) {
            // Das ist die schließende Klammer von itemsData
            console.log("✓ Found closing brace at line", i);
            console.log("  Line content:", line);
            // Füge das neue Item davor ein
            const oldLength = itemsContent.length;
            lines.splice(i, 0, item);
            itemsContent = lines.join('\n');
            console.log("✓ Added item to content. Old length:", oldLength, "New length:", itemsContent.length);
            console.log("✓ Content difference:", itemsContent.length - oldLength, "characters");
            
            // Füge das Item auch zu parsedItems hinzu für die Anzeige
            parsedItems[itemKey] = {
                label: itemLabel,
                weight: itemWeight,
                type: itemType,
                image: itemImage || undefined,
                description: itemDescription,
                unique: document.getElementById('itemUnique').checked,
                useable: document.getElementById('itemUseable').checked,
                shouldClose: document.getElementById('itemShouldClose').checked,
                clothe: document.getElementById('itemClothe').checked,
                client: clientExport ? { export: clientExport } : undefined,
                name: itemKey
            };
            
            renderItems();
            closeModal();
            showNotification('Item hinzugefügt! Vergiss nicht zu speichern!', 'success');
            return;
        }
    }
    
    console.log("ERROR: Could not find closing brace!");
    // Fallback: Füge es einfach am Ende hinzu
    const oldLength = itemsContent.length;
    itemsContent = itemsContent.replace(/^(\s*)\}$/m, '$1' + item + '\n$1}');
    console.log("Used fallback method. New content length:", itemsContent.length, "Old length:", oldLength);
    
    // Füge das Item auch zu parsedItems hinzu für die Anzeige
    parsedItems[itemKey] = {
        label: itemLabel,
        weight: itemWeight,
        type: itemType,
        image: itemImage || undefined,
        description: itemDescription,
        unique: document.getElementById('itemUnique').checked,
        useable: document.getElementById('itemUseable').checked,
        shouldClose: document.getElementById('itemShouldClose').checked,
        clothe: document.getElementById('itemClothe').checked,
        client: clientExport ? { export: clientExport } : undefined,
        name: itemKey
    };
    
    renderItems();
    closeModal();
    showNotification('Item hinzugefügt! Vergiss nicht zu speichern!', 'success');
}

function saveItems() {
    if (!itemsContent) {
        showNotification('Kein Content zum Speichern!', 'warning');
        return;
    }
    
    console.log("=== SAVE DEBUG ===");
    console.log("Speichere Content, Länge:", itemsContent.length);
    
    // Zeige neue Items in der Konsole (zur manuellen Bearbeitung)
    const originalItems = Object.keys(parsedItems);
    
    // Finde die neuesten Items (die die die längere Länge verursachen)
    console.log("=== NEUE ITEMS ZUM MANUELLEN KOPIEREN ===");
    
    fetch('https://darkroses_itemcreator/saveItems', {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json'
        },
        body: JSON.stringify({ items: itemsContent })
    });
    
    showNotification('Versuche zu speichern...', 'warning');
    
    // Zeige Info nach 2 Sekunden
    setTimeout(() => {
        const extraItems = itemsContent.length - 11242; // Original-Länge
        if (extraItems > 0) {
            showNotification('⚠️ Die Datei wird automatisch überschrieben. Bitte kopiere den neuen Content manuell in items.lua!', 'warning');
            
            // Kopiere den kompletten Content in die Zwischenablage
            navigator.clipboard.writeText(itemsContent).then(() => {
                console.log("✓ Content wurde in die Zwischenablage kopiert!");
            }).catch(err => {
                console.error("Fehler beim Kopieren:", err);
            });
        }
    }, 2000);
}

function updateImagePreview() {
    const imageInput = document.getElementById('itemImage').value;
    const preview = document.getElementById('imagePreview');
    
    if (imageInput) {
        preview.innerHTML = `<img src="nui://inventory_images/images/${imageInput}" alt="Preview" onerror="this.style.display='none'">`;
    } else {
        preview.innerHTML = '<span style="color: #999;">Kein Bild ausgewählt</span>';
    }
}

function handleSearch(e) {
    const searchTerm = e.target.value.toLowerCase();
    
    if (searchTerm === '') {
        renderItems();
        return;
    }
    
    const filtered = {};
    for (const [key, item] of Object.entries(parsedItems)) {
        if (key.toLowerCase().includes(searchTerm) || 
            (item.label && item.label.toLowerCase().includes(searchTerm))) {
            filtered[key] = item;
        }
    }
    
    renderItems(filtered);
}

function closeModal() {
    document.getElementById('itemModal').style.display = 'none';
    document.getElementById('itemForm').reset();
    document.getElementById('itemKey').disabled = false;
    currentEditingItem = null;
}

function closeMenu() {
    document.body.style.display = 'none';
    fetch('https://darkroses_itemcreator/close', {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json'
        }
    });
}

function showNotification(message, type = 'info') {
    const container = document.getElementById('notificationContainer');
    const notification = document.createElement('div');
    notification.className = `notification ${type}`;
    notification.textContent = message;
    
    container.appendChild(notification);
    
    setTimeout(() => {
        notification.remove();
    }, 3000);
}