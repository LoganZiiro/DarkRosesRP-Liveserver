$(document).ready(function() {
    const selectors = {
        homeView: '#messenger-home-view',
        chatView: '#messenger-chat-view',
        threadList: '#messenger-thread-list',
        homeEmpty: '#messenger-home-empty',
        messageList: '#messenger-message-list',
        contactSelect: '#messenger-contact-select',
        numberMode: '#messenger-number-mode',
        contactMode: '#messenger-contact-mode',
        toggleButtons: '.toggle-btn'
    };

    const state = {
        threads: [],
        currentThread: null,
        contacts: [],
        recipientMode: 'number',
        isLoadingThreads: false,
        isLoadingMessages: false,
        isSending: false,
        isCreatingThread: false,
        balance: 0,
        smsCost: 0,
        costEnabled: false,
        maxLength: 1024,
        isDebug: false
    };

    function debug(...args) {
        if (state.isDebug) {
            console.log('[Messenger]', ...args);
        }
    }

    $.post('https://DarkRoses_Phone/checkDebugMode', JSON.stringify({}), function(response) {
        state.isDebug = response && response.debug === true;
    });

    function showHomeView() {
        $(selectors.chatView).addClass('hidden');
        $(selectors.homeView).removeClass('hidden');
        $('#messenger-message-input').val('');
        $('#messenger-char-count').text(`0/${state.maxLength}`);
    }

    function showChatView() {
        $(selectors.homeView).addClass('hidden');
        $(selectors.chatView).removeClass('hidden');
    }

    $(document).on('tabChanged', function(event, tab) {
        if (tab === 'messenger') {
            showHomeView();
            $(selectors.threadList).empty().append('<div class="messenger-threads-loading">Unterhaltungen werden geladen…</div>');
            fetchBalance();
            fetchThreads();
        }
    });

    window.addEventListener('message', function(event) {
        const data = event.data;

        if (!data) return;

        if (data.action === 'messengerRefresh') {
            debug('Refresh angefordert');
            fetchThreads();
            if (state.currentThread) {
                fetchMessages(state.currentThread.id);
            }
        }

        if (data.action === 'messengerIncomingMessage') {
            debug('Neue Nachricht, aktualisiere Threadliste');
            fetchThreads();
            if (state.currentThread && data.threadId === state.currentThread.id) {
                fetchMessages(state.currentThread.id, true);
            }
        }
    });

    $('#messenger-back-btn').on('click', function() {
        state.currentThread = null;
        showHomeView();
    });

    $('#messenger-empty-new-chat').on('click', openNewChatDialog);

    $('#messenger-search').on('input', function() {
        renderThreads(filterThreads($(this).val().trim().toLowerCase()));
    });

    $('#messenger-new-chat').on('click', function() {
        openNewChatDialog();
    });

    $('#messenger-new-chat-cancel').on('click', function() {
        closeNewChatDialog();
    });

    $('#messenger-new-chat-create').on('click', function() {
        createNewThread();
    });

    $('#messenger-toggle-number').on('click', function() {
        setRecipientMode('number');
    });

    $('#messenger-toggle-contact').on('click', function() {
        setRecipientMode('contact');
    });

    $('#messenger-contact-select').on('change', validateNewThreadInputs);

    $('#messenger-recipient-number, #messenger-first-message').on('input', validateNewThreadInputs);

    $('#messenger-message-input').on('input', function() {
        const text = $(this).val().trim();
        const length = text.length;

        if (length > state.maxLength) {
            $(this).val(text.substring(0, state.maxLength));
            return;
        }

        $('#messenger-char-count').text(`${length}/${state.maxLength}`);
        $('#messenger-send-btn').prop('disabled', length === 0 || state.isSending);
    });

    $('#messenger-send-btn').on('click', function() {
        const message = $('#messenger-message-input').val().trim();
        if (!state.currentThread || message.length === 0 || state.isSending) return;

        sendMessage(state.currentThread.id, message);
    });

    $('#messenger-delete-thread').on('click', function() {
        if (!state.currentThread) return;

        showConfirmDialog('Unterhaltung wirklich löschen?', function() {
            deleteThread(state.currentThread.id);
        });
    });

    $('#messenger-call-contact').on('click', function() {
        if (!state.currentThread) return;

        $.post('https://DarkRoses_Phone/callNumber', JSON.stringify({ number: state.currentThread.number }));
    });

    function fetchThreads() {
        if (state.isLoadingThreads) return;
        state.isLoadingThreads = true;

        $.post('https://DarkRoses_Phone/getMessages', JSON.stringify({}), function(response) {
            state.isLoadingThreads = false;

            if (!response || !Array.isArray(response.threads)) {
                renderThreads([]);
                showThreadPlaceholder('Keine Gespräche gefunden');
                return;
            }

            state.threads = response.threads;
            renderThreads(filterThreads($('#messenger-search').val().trim().toLowerCase()));

            if (state.currentThread) {
                const found = state.threads.find(t => t.id === state.currentThread.id);
                if (found) {
                    selectThread(found, false);
                } else {
                    state.currentThread = null;
                    showThreadPlaceholder('Wähle eine Unterhaltung');
                }
            } else {
                showThreadPlaceholder('Wähle eine Unterhaltung');
            }
        }).fail(function() {
            state.isLoadingThreads = false;
            renderThreads([]);
            showThreadPlaceholder('Fehler beim Laden');
        });
    }

    function fetchMessages(threadId, keepScroll) {
        if (state.isLoadingMessages) return;
        state.isLoadingMessages = true;

        $(selectors.messageList).html('<div class="messenger-messages-loading">Nachrichten werden geladen…</div>');

        $.post('https://DarkRoses_Phone/getMessageThread', JSON.stringify({ threadId }), function(response) {
            state.isLoadingMessages = false;

            if (!response || !Array.isArray(response.messages)) {
                $(selectors.messageList).html('<div class="messenger-empty-message">Keine Nachrichten vorhanden</div>');
                return;
            }

            renderMessages(response.messages, keepScroll);

            if (state.currentThread && response.thread) {
                state.currentThread.unread = 0;
                state.currentThread.name = response.thread.name || state.currentThread.name;
                state.currentThread.number = response.thread.number || state.currentThread.number;
                state.currentThread.avatar = response.thread.avatar || state.currentThread.avatar;
                updateChatHeader(state.currentThread);
                renderThreads(filterThreads($('#messenger-search').val().trim().toLowerCase()));
            }
        }).fail(function() {
            state.isLoadingMessages = false;
            $(selectors.messageList).html('<div class="messenger-empty-message">Fehler beim Laden der Nachrichten</div>');
        });
    }

    function sendMessage(threadId, message) {
        if (state.balance < state.smsCost && state.costEnabled) {
            showError('Nicht genug Guthaben für diese SMS.');
            return;
        }

        state.isSending = true;
        $('#messenger-send-btn').prop('disabled', true);
        $('#messenger-message-input').prop('disabled', true);

        $.post('https://DarkRoses_Phone/sendMessage', JSON.stringify({
            threadId: threadId,
            message: message
        }), function(response) {
            state.isSending = false;
            $('#messenger-message-input').prop('disabled', false).val('');
            $('#messenger-char-count').text(`0/${state.maxLength}`);

            if (!response || !response.success) {
                showError(response && response.message || 'Fehler beim Senden der Nachricht.');
                return;
            }

            fetchBalance();
            fetchMessages(threadId, true);
            fetchThreads();
        }).fail(function() {
            state.isSending = false;
            $('#messenger-message-input').prop('disabled', false);
            showError('Netzwerkfehler beim Senden.');
        });
    }

    function createNewThread() {
        if (state.isCreatingThread) return;

        let number;
        const message = $('#messenger-first-message').val().trim();

        if (state.recipientMode === 'number') {
            number = $('#messenger-recipient-number').val().trim();
        } else {
            number = $(selectors.contactSelect).val();
        }

        if (!number || message.length === 0) {
            return;
        }

        if (state.balance < state.smsCost && state.costEnabled) {
            showError('Nicht genug Guthaben für diese SMS.');
            return;
        }

        state.isCreatingThread = true;
        $('#messenger-new-chat-create').prop('disabled', true);

        $.post('https://DarkRoses_Phone/createMessageThread', JSON.stringify({
            number: number,
            message: message
        }), function(response) {
            state.isCreatingThread = false;
            $('#messenger-new-chat-create').prop('disabled', false);

            if (!response || !response.success) {
                showError(response && response.message || 'Fehler beim Erstellen der Nachricht.');
                return;
            }

            closeNewChatDialog();
            fetchBalance();
            fetchThreads();

            if (response.thread && response.thread.id) {
                selectThread(response.thread, true);
            }
        }).fail(function() {
            state.isCreatingThread = false;
            $('#messenger-new-chat-create').prop('disabled', false);
            showError('Netzwerkfehler beim Senden.');
        });
    }

    function deleteThread(threadId) {
        $.post('https://DarkRoses_Phone/deleteMessageThread', JSON.stringify({ threadId }), function(response) {
            if (!response || !response.success) {
                showError(response && response.message || 'Fehler beim Löschen.');
                return;
            }

            state.currentThread = null;
            showHomeView();
            fetchThreads();
        }).fail(function() {
            showError('Netzwerkfehler beim Löschen.');
        });
    }

    function selectThread(thread, fetch) {
        if (!thread) return;

        state.currentThread = thread;
        showChatView();
        updateChatHeader(thread);

        if (fetch) {
            fetchMessages(thread.id, true);
        }
    }

    function updateChatHeader(thread) {
        const initials = (thread.name || thread.number || '?').substring(0, 1).toUpperCase();
        $('#messenger-chat-name').text(thread.name || 'Unbekannt');
        $('#messenger-chat-number').text(thread.number || 'Unbekannt');

        if (thread.avatar) {
            $('#messenger-chat-avatar').addClass('has-image').css({
                'background-image': `url('${thread.avatar}')`,
                'background-color': 'transparent'
            });
            $('#messenger-chat-avatar span').text('');
        } else {
            $('#messenger-chat-avatar').removeClass('has-image').css({
                'background-image': 'none',
                'background-color': getAvatarColor(thread.name || thread.number)
            });
            $('#messenger-chat-avatar span').text(initials);
        }
    }

    function renderThreads(threads) {
        const list = $(selectors.threadList);
        list.empty();

        if (!threads || threads.length === 0) {
            $(selectors.homeEmpty).removeClass('hidden');
            return;
        }

        $(selectors.homeEmpty).addClass('hidden');

        threads.forEach(thread => {
            const initials = (thread.name || thread.number || '?').substring(0, 1).toUpperCase();
            const avatarStyle = thread.avatar
                ? `style="background-image:url('${thread.avatar}')" class="messenger-thread-avatar has-image"`
                : `style="background-color:${getAvatarColor(thread.name || thread.number)}" class="messenger-thread-avatar"`;

            const item = $(`
                <div class="messenger-thread-card ${state.currentThread && state.currentThread.id === thread.id ? 'active' : ''}" data-thread-id="${thread.id}">
                    <div ${avatarStyle}>
                        <span>${thread.avatar ? '' : initials}</span>
                    </div>
                    <div class="messenger-thread-info">
                        <h4>${thread.name || 'Unbekannt'}</h4>
                        <div class="messenger-thread-preview">
                            <span>${thread.lastMessage || ''}</span>
                            <span class="messenger-thread-time">${formatTime(thread.lastTimestamp)}</span>
                        </div>
                    </div>
                </div>
            `);

            item.on('click', function() {
                selectThread(thread, true);
            });

            list.append(item);
        });
    }

    function renderMessages(messages, keepScroll) {
        const list = $(selectors.messageList);
        const wasAtBottom = isScrolledToBottom(list[0]);

        list.empty();

        if (!messages || messages.length === 0) {
            list.append('<div class="messenger-empty-message">Keine Nachrichten vorhanden</div>');
            return;
        }

        messages.forEach(message => {
            const wrapper = $(`
                <div class="messenger-message ${message.direction === 'outgoing' ? 'outgoing' : 'incoming'}">
                    <span class="messenger-message-text">${escapeHtml(message.message)}</span>
                    <span class="messenger-message-time">${formatTime(message.timestamp)}</span>
                </div>
            `);

            list.append(wrapper);
        });

        if (!keepScroll || wasAtBottom) {
            list.scrollTop(list[0].scrollHeight);
        }
    }

    function fetchBalance() {
        $.post('https://DarkRoses_Phone/getSmsBalance', JSON.stringify({}), function(response) {
            if (!response) return;

            state.balance = response.balance || 0;
            state.smsCost = response.smsCost || 0;
            state.costEnabled = response.costEnabled !== false;
            state.maxLength = response.maxLength || 1024;

            $('#messenger-hero-balance').text(`${(response.balance || 0).toFixed(2)} $`);
            $('#messenger-hero-cost').text(`SMS Kosten: ${(response.smsCost || 0).toFixed(2)} $`);
            $('#messenger-balance-text').text(`Guthaben: ${response.balance || 0}$ • SMS: ${response.smsCost || 0}$`);
            $('#messenger-message-input').attr('maxlength', state.maxLength);
            $('#messenger-char-count').text(`0/${state.maxLength}`);
        });
    }

    function filterThreads(search) {
        if (!search) return state.threads;

        return state.threads.filter(thread => {
            const name = (thread.name || '').toLowerCase();
            const number = (thread.number || '').toLowerCase();
            return name.includes(search) || number.includes(search);
        });
    }

    function showThreadPlaceholder(text) {
        $(selectors.messageList).html(`<div class="messenger-empty-message">${text}</div>`);
        $('#messenger-message-input').val('');
    }

    function setRecipientMode(mode) {
        state.recipientMode = mode;

        if (mode === 'number') {
            $(selectors.numberMode).removeClass('hidden');
            $(selectors.contactMode).addClass('hidden');
        } else {
            $(selectors.numberMode).addClass('hidden');
            $(selectors.contactMode).removeClass('hidden');
        }

        $(selectors.toggleButtons).removeClass('active');
        $(`.toggle-btn[data-mode="${mode}"]`).addClass('active');
        validateNewThreadInputs();
    }

    function loadContacts() {
        $.post('https://DarkRoses_Phone/getMessengerContacts', JSON.stringify({}), function(response) {
            const contacts = (response && response.contacts) || [];
            state.contacts = contacts;
            const select = $(selectors.contactSelect);
            select.empty();
            select.append('<option value="">Kontakt wählen…</option>');

            contacts.forEach(contact => {
                select.append(`<option value="${contact.number}" data-name="${contact.name || ''}">${contact.name || contact.number}</option>`);
            });
        });
    }

    function validateNewThreadInputs() {
        let isValid = false;

        if (state.recipientMode === 'number') {
            const number = $('#messenger-recipient-number').val().trim();
            const message = $('#messenger-first-message').val().trim();
            isValid = validateNumber(number) && message.length > 0;
        } else {
            const number = $(selectors.contactSelect).val();
            const message = $('#messenger-first-message').val().trim();
            isValid = number && message.length > 0;
        }

        $('#messenger-new-chat-create').prop('disabled', !isValid);
    }

    function openNewChatDialog() {
        $('#messenger-recipient-number').val('');
        $('#messenger-first-message').val('');
        $(selectors.contactSelect).val('');
        setRecipientMode('number');
        $('#messenger-new-chat-create').prop('disabled', true);
        $('#messenger-new-chat-dialog').removeClass('hidden');
        loadContacts();
    }

    function closeNewChatDialog() {
        $('#messenger-new-chat-dialog').addClass('hidden');
    }

    function showError(message) {
        const box = $('<div class="messenger-error"></div>').text(message);
        box.insertBefore('.messenger-compose-box');
        setTimeout(() => {
            box.fadeOut(200, function() {
                $(this).remove();
            });
        }, 3000);
    }

    function showConfirmDialog(message, onConfirm) {
        const existing = $('#messenger-confirm-dialog');
        if (existing.length) existing.remove();

        const dialog = $(`
            <div id="messenger-confirm-dialog" class="custom-dialog">
                <div class="dialog-content">
                    <h3>Bestätigung</h3>
                    <p>${message}</p>
                    <div class="dialog-buttons">
                        <button class="ghost-btn" id="messenger-confirm-cancel">Abbrechen</button>
                        <button class="danger" id="messenger-confirm-ok">Löschen</button>
                    </div>
                </div>
            </div>
        `);

        dialog.find('#messenger-confirm-cancel').on('click', function() {
            dialog.remove();
        });

        dialog.find('#messenger-confirm-ok').on('click', function() {
            if (typeof onConfirm === 'function') onConfirm();
            dialog.remove();
        });

        $('body').append(dialog);
    }

    function validateNumber(number) {
        return number && number.length >= 5 && number.length <= 12 && /^\d+$/.test(number);
    }

    function escapeHtml(text) {
        return text
            .replace(/&/g, '&amp;')
            .replace(/</g, '&lt;')
            .replace(/>/g, '&gt;')
            .replace(/"/g, '&quot;')
            .replace(/'/g, '&#39;');
    }

    function formatTime(timestamp) {
        if (!timestamp) return '';

        const date = new Date(timestamp * 1000);
        const now = new Date();

        const isToday = date.toDateString() === now.toDateString();
        const isYesterday = new Date(now - 86400000).toDateString() === date.toDateString();

        const hours = date.getHours().toString().padStart(2, '0');
        const minutes = date.getMinutes().toString().padStart(2, '0');

        if (isToday) return `${hours}:${minutes}`;
        if (isYesterday) return `Gestern ${hours}:${minutes}`;

        const day = date.getDate().toString().padStart(2, '0');
        const month = (date.getMonth() + 1).toString().padStart(2, '0');

        return `${day}.${month}. ${hours}:${minutes}`;
    }

    function getAvatarColor(input) {
        const colors = ['#EF5350', '#EC407A', '#AB47BC', '#7E57C2', '#5C6BC0', '#42A5F5', '#26A69A', '#66BB6A', '#FFCA28', '#FFA726'];
        let hash = 0;
        const text = (input || 'A').toString();

        for (let i = 0; i < text.length; i++) {
            hash = text.charCodeAt(i) + ((hash << 5) - hash);
        }

        return colors[Math.abs(hash) % colors.length];
    }

    function isScrolledToBottom(element) {
        if (!element) return true;
        return element.scrollHeight - element.scrollTop <= element.clientHeight + 10;
    }
});
