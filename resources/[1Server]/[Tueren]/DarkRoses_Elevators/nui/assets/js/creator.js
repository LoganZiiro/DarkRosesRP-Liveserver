// Data
shells = [
];

elevators = [
];

// Navigation
document.querySelectorAll('.nav-link').forEach(link => {
    link.addEventListener('click', (e) => {
        e.preventDefault();

        // Update nav
        document.querySelectorAll('.nav-link').forEach(l => l.classList.remove('active'));
        link.classList.add('active');

        // Update pages
        const pageId = link.dataset.page + '-page';
        document.querySelectorAll('.page').forEach(p => p.classList.remove('active'));
        document.getElementById(pageId).classList.add('active');
    });
});

// Render functions
function renderShells() {
    const grid = document.getElementById('shells-grid');

    if (shells.length === 0) {
        grid.innerHTML = `
                    <div class="empty-state">
                        <h3>No shells found</h3>
                        <p>Get started by creating your first shell</p>
                        <button class="btn" onclick="createShell()">Add Shell</button>
                    </div>
                `;
        return;
    }

    grid.innerHTML = shells.map(shell => {

        if(shell.enabled) shell.status="enabled"; else shell.status="disabled";

        return `
                <div class="card">
                    <div class="card-header">
                        <h3 class="card-title">${shell.name}</h3>
                    </div>
                    <div class="card-body">
                        <div class="card-row">
                            <span class="card-label">Left door</span>
                            <span class="card-value">${shell.leftDoor}</span>
                        </div>
                        <div class="card-row">
                            <span class="card-label">Right Door</span>
                            <span class="card-value">${shell.rightDoor}</span>
                        </div>
                    </div>
                    <div class="card-footer">
                        <span class="status ${shell.status}">${shell.status}</span>
                        <div class="actions">
                            <button class="btn-sm btn-delete" onclick="deleteShell('${shell.name}')">Delete</button>
                        </div>
                    </div>
                </div>
            `;
    }).join('');
}

function renderElevators() {
    const grid = document.getElementById('elevators-grid');

    if (elevators.length === 0) {
        grid.innerHTML = `
                    <div class="empty-state">
                        <h3>No elevators found</h3>
                        <p>Create your first elevator to get started</p>
                        <button class="btn" onclick="createElevator()">Add Elevator</button>
                    </div>
                `;
        return;
    }

    grid.innerHTML = elevators.map(elevator => {
        if(elevator.enabled) elevator.status="enabled"; else elevator.status="disabled";

        let btn=``;
        if(!elevator.enabled){
            btn=`
                 <div class="actions">
                    <button class="btn-sm btn-edit" onclick="editElevator(${elevator.id})">Edit</button>
                    <button class="btn-sm btn-delete" onclick="deleteElevator(${elevator.id})">Enable</button>
                 </div>`;
        } else {
            btn=`
                 <div class="actions">
                    <button class="btn-sm btn-delete" onclick="deleteElevator(${elevator.id})">Disable</button>
                 </div>`;
        }

        return `
                <div class="card">
                    <div class="card-header">
                        <h3 class="card-title">${elevator.name}</h3>
                        <div class="card-id">${elevator.id}</div>
                    </div>
                    <div class="card-body">
                        <div class="card-row">
                            <span class="card-label">Shell</span>
                            <span class="card-value">${elevator.shell}</span>
                        </div>
                        <div class="card-row">
                            <span class="card-label">Floors</span>
                            <span class="card-value">${elevator.floor}</span>
                        </div>
                        <div class="card-row">
                            <span class="card-label">Zone</span>
                            <span class="card-value">${elevator.zone}</span>
                        </div>
                    </div>
                    <div class="card-footer">
                        <span class="status ${elevator.status}">${elevator.status}</span>
                        ${btn}
                    </div>
                </div>
            `;

    }).join('');
}

// CRUD operations
function createShell() {
    nuiCallback("createShell");
    $("#admin-panel").hide();
}

function createElevator() {
    nuiCallback("newElevator");
    $("#admin-panel").hide();
}

function editElevator(id) {
    nuiCallback("editElevator", {id:id});
    $("#admin-panel").hide();
}

function deleteShell(id) {
    nuiCallback("deleteShell", {name:id});
    $("#admin-panel").hide();
}

function deleteElevator(id) {
    nuiCallback("deleteElevator", {id:id});
    $("#admin-panel").hide();
}


$(document).ready(function(){
// Initialize
    $("#admin-panel").hide();
    renderShells();
    renderElevators();
});