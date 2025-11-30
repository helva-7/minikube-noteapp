// In Kubernetes, we will access the API relative to the domain
// For local testing, you might need to change this, but for the final project:
const API_URL = '/api'; 

async function loadNotes() {
    try {
        // We fetch from /api/notes
        // NGINX will route "/api" to our backend container
        const response = await fetch(`${API_URL}/notes`);
        const notes = await response.json();
        
        const list = document.getElementById('notesList');
        list.innerHTML = '';
        
        notes.forEach(note => {
            const li = document.createElement('li');
            li.innerHTML = `
                ${note.content} 
                <button class="delete-btn" onclick="deleteNote(${note.id})">X</button>
            `;
            list.appendChild(li);
        });
    } catch (error) {
        console.error('Error loading notes:', error);
    }
}

async function addNote() {
    const input = document.getElementById('noteInput');
    const content = input.value;
    if (!content) return;

    try {
        await fetch(`${API_URL}/add`, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({ content })
        });
        input.value = '';
        loadNotes();
    } catch (error) {
        console.error('Error adding note:', error);
    }
}

async function deleteNote(id) {
    try {
        await fetch(`${API_URL}/delete`, {
            method: 'POST', // Using POST as per our backend logic
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({ id })
        });
        loadNotes();
    } catch (error) {
        console.error('Error deleting note:', error);
    }
}

// Load notes when page starts
loadNotes();