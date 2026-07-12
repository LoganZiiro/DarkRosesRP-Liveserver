function CreatePhone(src, identifier, number, avatar, contacts, messages, accounts, mail, notes, apps, gallery, call_history, phone_position, voicemails)
  local self = {}

  self.source = src
  self.identifier = identifier
  self.number = number
  self.contacts = contacts and json.decode(contacts) or {}
  self.messages = messages and json.decode(messages) or {}
  self.callHistory = call_history and json.decode(call_history) or {}
  self.accounts = accounts and json.decode(accounts) or {}
  self.mail = mail and json.decode(mail) or {}
  self.gallery = gallery and json.decode(gallery) or {}
  self.notes = notes and json.decode(notes) or {}
  self.apps = apps and json.decode(apps) or {}
  self.phonePosition = phone_position and json.decode(phone_position) or {x = 0, y = 0, z = 0, rx = 0, ry = 0, rz = 0}
  self.voicemails = voicemails and json.decode(voicemails) or {}
  self.settings = {}

  -- Prepaid-SIM-System: Nummer, Kontakte, Messages, Anrufliste, Voicemails
  -- und Guthaben gehoeren zur aktiven SIM (homelands_phone_sims)
  self.sims = {} -- { { id, number, balance, active } }
  self.activeSimId = nil

  self.getSims = function()
    return self.sims
  end

  self.setSims = function(sims)
    self.sims = sims or {}
  end

  self.getActiveSimId = function()
    return self.activeSimId
  end

  self.getSimBalance = function()
    for _, sim in pairs(self.sims) do
      if sim.id == self.activeSimId then
        return tonumber(sim.balance) or 0
      end
    end
    return 0
  end

  self.updateSimBalance = function(simId, balance)
    for _, sim in pairs(self.sims) do
      if sim.id == simId then
        sim.balance = balance
      end
    end
  end

  -- Laedt die Daten einer SIM-Zeile (DB) als aktive Daten ins Handy
  self.setActiveSimData = function(simRow)
    self.activeSimId = simRow.id
    self.number = simRow.phone_number
    self.contacts = simRow.contacts and json.decode(simRow.contacts) or {}
    self.messages = simRow.messages and json.decode(simRow.messages) or {}
    self.callHistory = simRow.call_history and json.decode(simRow.call_history) or {}
    self.voicemails = simRow.voicemails and json.decode(simRow.voicemails) or {}

    for _, sim in pairs(self.sims) do
      sim.active = (sim.id == simRow.id)
    end
  end

  self.clearActiveSimData = function()
    self.activeSimId = nil
    self.number = nil
    self.contacts = {}
    self.messages = {}
    self.callHistory = {}
    self.voicemails = {}
  end

  self.setSettings = function(settings)
    self.settings = settings
  end

  self.getPhonePosition = function()
    return self.phonePosition
  end

  self.setPhonePosition = function(position)
    self.phonePosition = position
  end

  self.getNumber = function()
    return self.number
  end

  self.getContacts = function()
    return self.contacts
  end

  self.getMessages = function(number)
    if number then
      if not self.messages[number] then
        self.messages[number] = { chat = {} }
      end

      self.messages[number].hide = false;
      return self.messages[number]
    end

    return self.messages
  end

  self.addMessage = function(number, from, id, msg, gps, images, sent, timestamp, contact, delivered)
    if not self.messages[number] then
      self.messages[number] = { chat = {} }
    end

    self.messages[number].hide = false;
    table.insert(self.messages[number].chat, { from = from, id = id, msg = msg, gps = gps, images = images, read = sent, timestamp = timestamp, contact = contact, delivered = delivered, seen = false })
  end

  -- Eigene Nachrichten im Chat mit `number` als zugestellt markieren (✓✓)
  self.markChatDelivered = function(number)
    if not self.messages[number] then return end
    for _, m in pairs(self.messages[number].chat) do
      if m.from == self.number then
        m.delivered = true
      end
    end
  end

  -- Eigene Nachrichten im Chat mit `number` als gelesen markieren (✓✓ blau)
  self.markChatSeen = function(number)
    if not self.messages[number] then return end
    for _, m in pairs(self.messages[number].chat) do
      if m.from == self.number then
        m.delivered = true
        m.seen = true
      end
    end
  end

  -- Chat-Hintergrund pro Kontakt (wird im messages-JSON der SIM mitgespeichert)
  self.setChatWallpaper = function(number, wallpaper)
    if not self.messages[number] then
      self.messages[number] = { chat = {} }
    end
    self.messages[number].wallpaper = wallpaper
  end

  self.removeMessage = function(number, id)
    if not self.messages[number] or not self.messages[number].chat then return end
    for k, v in pairs(self.messages[number].chat) do
      if v.id == id then
        table.remove(self.messages[number].chat, k)
      end
    end
  end

  self.markRead = function(to)
    if not self.messages[to] then return end
    for k, v in pairs(self.messages[to].chat) do
      self.messages[to].chat[k].read = true
    end
  end

  self.closeChat = function(number)
    self.messages[number].hide = true;
  end

  self.deleteChat = function(number)
    self.messages[number] = nil;
  end

  self.addContact = function(id, name, number, profile, favourite)
    -- Generate ID if not provided
    if not id then
      id = "contact_" .. os.time() .. "_" .. math.random(1000, 9999)
    end
    self.contacts[#self.contacts + 1] = { id = id, name = name, number = number, profile = profile, favourite = favourite or false }
  end

  self.removeContact = function(id)
    for k, v in pairs(self.contacts) do
      if v.id == id then
        table.remove(self.contacts, k)
      end
    end
  end

  self.editContact = function(id, name, number, profile, favourite)
    for k, v in pairs(self.contacts) do
      if v.id == id then
        self.contacts[k] = { id = id, name = name, number = number, profile = profile, favourite = favourite or false }
      end
    end
  end

  self.toggleFavorite = function(id)
    for k, v in pairs(self.contacts) do
      if v.id == id then
        self.contacts[k].favourite = not self.contacts[k].favourite
        return self.contacts[k].favourite
      end
    end
    return false
  end

  self.findContact = function(number)
    local val = { name = number, number = number, avatar = nil, exists = false }
    local isDefault = false

    for k, v in pairs(Config.DefaultContacts) do
      if v.number == number then
        isDefault = v
      end
    end

    if isDefault then
      val = { name = isDefault.name, number = number, exists = true }
    end

    for k, v in pairs(self.contacts) do
      if number == v.number then
        val = { id = v.id, name = v.name, number = number, avatar = v.profile, exists = true }
      end
    end

    return val
  end

  self.getCallHistory = function()
    return self.callHistory
  end

  self.addToCallhistory = function(number, time, missed, hidden, read, duration, cost, outgoing)
    self.callHistory[#self.callHistory + 1] = { id = #self.callHistory + 1, number = number, hidden = hidden, time = time, missed = missed, read = read, duration = duration or 0, cost = cost or 0, outgoing = outgoing or false }
  end

  self.deleteCallLog = function(id)
    for k, v in pairs(self.callHistory) do
      if v.id == id then
        table.remove(self.callHistory, k)
      end
    end
  end

  self.markCallsRead = function()
    for k, v in pairs(self.callHistory) do
      v.read = true
    end
  end

  self.setAccount = function(name, data)
    self.accounts[name] = data
  end

  self.removeAccount = function(name)
    self.accounts[name] = nil
  end

  self.getAccount = function(name)
    return self.accounts[name]
  end

  self.getGallery = function()
    return self.gallery
  end

  self.addImageToGallery = function(id, img, date)
    self.gallery[#self.gallery + 1] = { id = id, img = img, date = date }
  end

  self.deleteImage = function(id)
    for k, v in pairs(self.gallery) do
      if v.id == id then
        table.remove(self.gallery, k)
      end
    end
  end

  self.getMail = function()
    return self.mail
  end

  self.deleteEmail = function(id)
    for k, v in pairs(self.mail) do
      if v.id == id then
        table.remove(self.mail, k)
      end
    end
  end

  self.addMail = function(email)
    self.mail[#self.mail + 1] = email
  end

  self.getNotes = function()
    return self.notes
  end

  self.addNote = function(id, content)
    self.notes[#self.notes + 1] = { id = id, content = content }
  end

  self.deleteNote = function(id)
    for k, v in pairs(self.notes) do
      if v.id == id then
        table.remove(self.notes, k)
      end
    end
  end

  self.updateNote = function(id, content)
    for k, v in pairs(self.notes) do
      if v.id == id then
        v.content = content
      end
    end
  end

  self.getApps = function()
    return self.apps
  end

  self.addApp = function(app)
    table.insert(self.apps, app)
  end

  self.removeApp = function(app)
    for k, v in pairs(self.apps) do
      if v == app then
        table.remove(self.apps, k)
      end
    end
  end

  self.getVoicemails = function()
    return self.voicemails
  end

  self.addVoicemail = function(id, from, duration, timestamp, audioUrl)
    -- Check if we're at the maximum limit
    if #self.voicemails >= Config.MailboxSystem.maxVoicemails then
      -- Remove the oldest voicemail
      table.remove(self.voicemails, 1)
    end

    table.insert(self.voicemails, {
      id = id,
      from = from,
      duration = duration,
      timestamp = timestamp,
      audioUrl = audioUrl,
      listened = false
    })

    -- In der DB (aktive SIM) speichern, damit die Voicemail einen Relog ueberlebt
    SaveActiveSim(self)
  end

  self.deleteVoicemail = function(id)
    for k, v in pairs(self.voicemails) do
      if v.id == id then
        table.remove(self.voicemails, k)
        SaveActiveSim(self)
        break
      end
    end
  end

  self.markVoicemailListened = function(id)
    for k, v in pairs(self.voicemails) do
      if v.id == id then
        -- Nur speichern, wenn sich der Status tatsaechlich aendert
        if not self.voicemails[k].listened then
          self.voicemails[k].listened = true
          SaveActiveSim(self)
        end
        break
      end
    end
  end

  self.reset = function()
    self.contacts = {}
    self.messages = {}
    self.callHistory = {}
    self.accounts = {}
    self.mail = {}
    self.gallery = {}
    self.settings = {}
    self.notes = {}
    self.voicemails = {}
  end

  return self
end
