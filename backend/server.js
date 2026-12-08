const express = require('express');
const cors = require('cors');
const fs = require('fs');
const path = require('path');

const app = express();
const PORT = 5000;
const DB_PATH = path.join(__dirname, 'db.json');

app.use(cors());
app.use(express.json());

// Helper functions to read/write our simple JSON database
function readDB() {
  const data = fs.readFileSync(DB_PATH, 'utf-8');
  return JSON.parse(data);
}

function writeDB(data) {
  fs.writeFileSync(DB_PATH, JSON.stringify(data, null, 2), 'utf-8');
}

function generateId(prefix) {
  return prefix + Date.now();
}

// ==========================================
// 0. HEALTH CHECK
// ==========================================
app.get('/', (req, res) => {
  res.json({ message: 'Dormly Backend API is running!' });
});

// ==========================================
// 1. AUTH ROUTES (Signup, Login, Profile)
// ==========================================
app.post('/api/auth/signup', (req, res) => {
  const { role, name, hostelName, email, password, phone, gender, workplace, city } = req.body;

  if (!email || !password || !role) {
    return res.status(400).json({ message: 'Role, email, and password are required.' });
  }

  const db = readDB();
  const existingUser = db.users.find((u) => u.email.toLowerCase() === email.toLowerCase());
  if (existingUser) {
    return res.status(409).json({ message: 'Email is already registered.' });
  }

  const newUser = {
    id: generateId('u'),
    role, // 'seeker' or 'owner'
    name: name || '',
    hostelName: hostelName || '',
    email,
    password,
    phone: phone || '',
    gender: gender || '',
    workplace: workplace || '',
    city: city || '',
    isVerified: true,
  };

  db.users.push(newUser);
  writeDB(db);

  res.status(201).json({
    message: 'Account created successfully!',
    user: newUser,
  });
});

app.post('/api/auth/login', (req, res) => {
  const { email, password } = req.body;

  if (!email || !password) {
    return res.status(400).json({ message: 'Email and password are required.' });
  }

  const db = readDB();
  const user = db.users.find(
    (u) => u.email.toLowerCase() === email.toLowerCase() && u.password === password
  );

  if (!user) {
    return res.status(401).json({ message: 'Invalid email or password.' });
  }

  res.json({
    message: 'Login successful!',
    user,
  });
});

app.get('/api/auth/profile/:userId', (req, res) => {
  const db = readDB();
  const user = db.users.find((u) => u.id === req.params.userId);

  if (!user) {
    return res.status(404).json({ message: 'User not found.' });
  }

  res.json(user);
});

app.put('/api/auth/profile/:userId', (req, res) => {
  const db = readDB();
  const index = db.users.findIndex((u) => u.id === req.params.userId);

  if (index === -1) {
    return res.status(404).json({ message: 'User not found.' });
  }

  const { role, isVerified, ...changes } = req.body;
  db.users[index] = { ...db.users[index], ...changes, id: req.params.userId };
  writeDB(db);

  res.json({
    message: 'Profile updated!',
    user: db.users[index],
  });
});

// ==========================================
// 2. HOSTEL ROUTES (Explore, Details, Add/Edit/Delete)
// ==========================================
app.get('/api/hostels', (req, res) => {
  const { search, gender, maxPrice, hasMeals, ownerId } = req.query;
  const db = readDB();
  let hostels = db.hostels;

  // Owners see all their listings; everyone else only sees approved ones
  if (ownerId) {
    hostels = hostels.filter((h) => h.ownerId === ownerId);
  } else {
    hostels = hostels.filter((h) => h.status === 'Live');
  }
  if (search) {
    const q = search.toLowerCase();
    hostels = hostels.filter(
      (h) =>
        h.name.toLowerCase().includes(q) ||
        h.area.toLowerCase().includes(q) ||
        h.city.toLowerCase().includes(q)
    );
  }
  if (gender && gender !== 'All') {
    hostels = hostels.filter((h) => h.genderType.toLowerCase() === gender.toLowerCase());
  }
  if (maxPrice) {
    hostels = hostels.filter((h) => h.price <= Number(maxPrice));
  }
  if (hasMeals === 'true') {
    hostels = hostels.filter((h) => h.hasMeals === true);
  }

  res.json(hostels);
});

app.get('/api/hostels/:id', (req, res) => {
  const db = readDB();
  const hostel = db.hostels.find((h) => h.id === req.params.id);

  if (!hostel) {
    return res.status(404).json({ message: 'Hostel not found.' });
  }

  res.json(hostel);
});

app.post('/api/hostels', (req, res) => {
  const db = readDB();
  const body = req.body;

  if (!body.name || !body.city || !body.area) {
    return res.status(400).json({ message: 'Name, city, and area are required.' });
  }

  const newHostel = {
    id: generateId('h'),
    ownerId: body.ownerId || 'u2',
    name: body.name,
    city: body.city,
    area: body.area,
    address: body.address || '',
    genderType: body.genderType || 'Boys',
    description: body.description || '',
    rating: 0.0,
    distanceText: body.distanceText || '10 min',
    price: body.price || (body.rooms && body.rooms[0]?.rent) || 12000,
    bedsLeft: body.bedsLeft || 4,
    status: 'Pending approval',
    isVerified: false,
    hasMeals: (body.facilities || []).includes('Meals'),
    isFeatured: false,
    latitude: body.latitude || 24.8607,
    longitude: body.longitude || 67.0011,
    facilities: body.facilities || [],
    safety: body.safety || [],
    gateTiming: body.gateTiming || '11:00 PM',
    extraCosts: body.extraCosts || '',
    rooms: body.rooms || [],
    photos: body.photos || {},
  };

  db.hostels.unshift(newHostel);
  writeDB(db);

  res.status(201).json({
    message: 'Hostel submitted for approval!',
    hostel: newHostel,
  });
});

app.put('/api/hostels/:id', (req, res) => {
  const db = readDB();
  const index = db.hostels.findIndex((h) => h.id === req.params.id);

  if (index === -1) {
    return res.status(404).json({ message: 'Hostel not found.' });
  }

  const { status, isVerified, ownerId, ...changes } = req.body;
  db.hostels[index] = { ...db.hostels[index], ...changes, id: req.params.id };
  writeDB(db);

  res.json({
    message: 'Hostel updated!',
    hostel: db.hostels[index],
  });
});

app.delete('/api/hostels/:id', (req, res) => {
  const db = readDB();
  const index = db.hostels.findIndex((h) => h.id === req.params.id);

  if (index === -1) {
    return res.status(404).json({ message: 'Hostel not found.' });
  }

  db.hostels.splice(index, 1);
  writeDB(db);

  res.json({ message: 'Hostel deleted!' });
});

// ==========================================
// 3. REQUESTS ROUTES (Seeker & Owner)
// ==========================================
app.get('/api/requests', (req, res) => {
  const { seekerId, ownerId, status } = req.query;
  const db = readDB();
  let requests = db.requests;

  if (seekerId) {
    requests = requests.filter((r) => r.seekerId === seekerId);
  }
  if (ownerId) {
    requests = requests.filter((r) => r.ownerId === ownerId);
  }
  if (status && status !== 'All') {
    requests = requests.filter((r) => r.status.toLowerCase() === status.toLowerCase());
  }

  res.json(requests);
});

app.post('/api/requests', (req, res) => {
  const db = readDB();
  const body = req.body;

  if (!body.hostelId || !body.seekerName) {
    return res.status(400).json({ message: 'hostelId and seekerName are required.' });
  }

  const newRequest = {
    id: generateId('r'),
    hostelId: body.hostelId,
    hostelName: body.hostelName || 'Sunrise Hostel',
    ownerId: body.ownerId || 'u2',
    seekerId: body.seekerId || 'u1',
    seekerName: body.seekerName,
    seekerSubtitle: body.seekerSubtitle || 'Verified phone',
    roomType: body.roomType || 'Double',
    moveInDate: body.moveInDate || '1 Dec',
    budget: body.budget || 'Rs 10–14k',
    message: body.message || '',
    status: body.status || 'Pending',
    isActive: true,
  };

  db.requests.unshift(newRequest);
  writeDB(db);

  res.status(201).json({
    message: 'Request sent successfully!',
    request: newRequest,
  });
});

app.patch('/api/requests/:id/status', (req, res) => {
  // Pending > Accepted > Visit requested > Visit scheduled > Visited > Booked
  // (or Rejected / Expired at any point)
  const { status } = req.body;
  const db = readDB();
  const index = db.requests.findIndex((r) => r.id === req.params.id);

  if (index === -1) {
    return res.status(404).json({ message: 'Request not found.' });
  }

  if (!db.requests[index].isActive) {
    return res.status(409).json({ message: 'This request is already closed.' });
  }

  const activeStatuses = ['Pending', 'Accepted', 'Visit requested', 'Visit scheduled', 'Visited'];
  if (status === 'Booked' && db.requests[index].status !== 'Booked') {
    const hostel = db.hostels.find((h) => h.id === db.requests[index].hostelId);
    if (hostel && hostel.bedsLeft > 0) hostel.bedsLeft -= 1;
  }
  db.requests[index].status = status;
  if (req.body.visitSlot) db.requests[index].visitSlot = req.body.visitSlot;
  db.requests[index].isActive = activeStatuses.includes(status);
  writeDB(db);

  res.json({
    message: `Request marked as ${status}`,
    request: db.requests[index],
  });
});

// ==========================================
// 4. FAVORITES ROUTES
// ==========================================
app.get('/api/favorites/:userId', (req, res) => {
  const db = readDB();
  const favIds = db.favorites
    .filter((f) => f.userId === req.params.userId)
    .map((f) => f.hostelId);

  const favoriteHostels = db.hostels.filter((h) => favIds.includes(h.id));
  res.json(favoriteHostels);
});

app.post('/api/favorites/toggle', (req, res) => {
  const { userId, hostelId } = req.body;
  if (!userId || !hostelId) {
    return res.status(400).json({ message: 'userId and hostelId are required.' });
  }

  const db = readDB();
  const existingIndex = db.favorites.findIndex(
    (f) => f.userId === userId && f.hostelId === hostelId
  );

  let isFavorite = false;
  if (existingIndex !== -1) {
    db.favorites.splice(existingIndex, 1);
    isFavorite = false;
  } else {
    db.favorites.push({ userId, hostelId });
    isFavorite = true;
  }

  writeDB(db);
  res.json({
    message: isFavorite ? 'Added to favorites' : 'Removed from favorites',
    isFavorite,
  });
});

// ==========================================
// 5. REVIEWS ROUTES
// ==========================================
app.get('/api/reviews/:hostelId', (req, res) => {
  const db = readDB();
  const reviews = db.reviews.filter((r) => r.hostelId === req.params.hostelId);
  res.json(reviews);
});

app.post('/api/reviews', (req, res) => {
  const db = readDB();
  const { hostelId, name, tag, rating, comment } = req.body;

  if (!hostelId || !comment || !rating) {
    return res.status(400).json({ message: 'hostelId, rating, and comment are required.' });
  }

  const newReview = {
    id: generateId('rev'),
    hostelId,
    name: name || 'Ali Raza',
    tag: tag || 'Verified resident',
    rating: Number(rating),
    date: 'Just now',
    isVerified: true,
    comment,
    ownerReply: '',
  };

  db.reviews.unshift(newReview);

  const hostel = db.hostels.find((h) => h.id === hostelId);
  if (hostel) {
    const all = db.reviews.filter((r) => r.hostelId === hostelId);
    const total = all.reduce((sum, r) => sum + r.rating, 0);
    hostel.rating = Math.round((total / all.length) * 10) / 10;
  }
  writeDB(db);

  res.status(201).json({
    message: 'Review added!',
    review: newReview,
  });
});

app.patch('/api/reviews/:id/reply', (req, res) => {
  const { ownerReply } = req.body;
  const db = readDB();
  const index = db.reviews.findIndex((r) => r.id === req.params.id);

  if (index === -1) {
    return res.status(404).json({ message: 'Review not found.' });
  }

  db.reviews[index].ownerReply = ownerReply || '';
  writeDB(db);

  res.json({
    message: 'Reply posted!',
    review: db.reviews[index],
  });
});

// ==========================================
// 6. ROOMMATE BOARD ROUTES
// ==========================================
app.get('/api/roommates', (req, res) => {
  const { tag } = req.query;
  const db = readDB();
  let roommates = db.roommates;

  if (tag && tag !== 'All') {
    roommates = roommates.filter((r) => (r.tags || []).includes(tag));
  }

  res.json(roommates);
});

app.post('/api/roommates', (req, res) => {
  const db = readDB();
  const body = req.body;

  const newPost = {
    id: generateId('rm'),
    userId: body.userId || 'u1',
    name: body.name || 'Ali Raza',
    university: body.university || 'FAST University',
    budget: body.budget || 'Rs 10k - 15k',
    area: body.area || 'Near FAST',
    moveIn: body.moveIn || '1 Dec',
    bio: body.bio || '',
    tags: body.tags || [],
  };

  db.roommates.unshift(newPost);
  writeDB(db);

  res.status(201).json({
    message: 'Roommate post created!',
    roommate: newPost,
  });
});

// ==========================================
// 7. CHAT ROUTES
// ==========================================
// Open the seeker's chat about a hostel, creating it on first contact
app.post('/api/chats', (req, res) => {
  const { seekerId, hostelId } = req.body;
  const db = readDB();
  const seeker = db.users.find((u) => u.id === seekerId);
  const hostel = db.hostels.find((h) => h.id === hostelId);

  if (!seeker || !hostel) {
    return res.status(404).json({ message: 'Seeker or hostel not found.' });
  }

  const existing = db.chats.find(
    (c) =>
      c.seekerId === seekerId &&
      c.ownerId === hostel.ownerId &&
      (c.hostelId === hostelId || c.hostelName.split(' · ')[0] === hostel.name)
  );
  if (existing) return res.json(existing);

  const owner = db.users.find((u) => u.id === hostel.ownerId);
  const chat = {
    id: generateId('c'),
    seekerId,
    seekerName: seeker.name,
    ownerId: hostel.ownerId,
    ownerName: owner ? owner.name : 'Owner',
    hostelId,
    hostelName: hostel.name,
    lastMessage: '',
    time: 'Just now',
    unreadCount: 0,
    messages: [],
  };

  db.chats.unshift(chat);
  writeDB(db);
  res.status(201).json(chat);
});

app.get('/api/chats/:userId', (req, res) => {
  const db = readDB();
  const userChats = db.chats.filter(
    (c) => c.seekerId === req.params.userId || c.ownerId === req.params.userId
  );
  res.json(userChats);
});

app.get('/api/chats/:chatId/messages', (req, res) => {
  const db = readDB();
  const chat = db.chats.find((c) => c.id === req.params.chatId);

  if (!chat) {
    return res.status(404).json({ message: 'Chat not found.' });
  }

  res.json(chat.messages);
});

app.post('/api/chats/:chatId/messages', (req, res) => {
  const { senderRole, text } = req.body;
  if (!text) {
    return res.status(400).json({ message: 'Message text is required.' });
  }

  const db = readDB();
  const index = db.chats.findIndex((c) => c.id === req.params.chatId);

  if (index === -1) {
    return res.status(404).json({ message: 'Chat not found.' });
  }

  const newMessage = {
    id: generateId('m'),
    senderId: req.body.senderId || '',
    senderRole: senderRole || 'seeker',
    text,
    createdAt: new Date().toISOString(),
  };

  db.chats[index].messages.push(newMessage);
  db.chats[index].lastMessage = text;
  db.chats[index].time = 'Just now';
  writeDB(db);

  res.status(201).json(newMessage);
});

// ==========================================
// 8. ADMIN ROUTES
// ==========================================
app.get('/api/admin/stats', (req, res) => {
  const db = readDB();
  const stats = {
    totalUsers: db.users.filter(u => u.role !== 'admin').length,
    totalOwners: db.users.filter(u => u.role === 'owner').length,
    totalSeekers: db.users.filter(u => u.role === 'seeker').length,
    totalHostels: db.hostels.length,
    liveHostels: db.hostels.filter(h => h.status === 'Live').length,
    pendingHostels: db.hostels.filter(h => h.status === 'Pending approval').length,
    totalRequests: db.requests.length,
    pendingRequests: db.requests.filter(r => r.status === 'Pending').length,
  };
  res.json(stats);
});

app.get('/api/admin/users', (req, res) => {
  const { role } = req.query;
  const db = readDB();
  let users = db.users.filter(u => u.role !== 'admin');
  if (role) users = users.filter(u => u.role === role);
  res.json(users);
});

app.patch('/api/admin/users/:id/verify', (req, res) => {
  const { isVerified } = req.body;
  const db = readDB();
  const index = db.users.findIndex(u => u.id === req.params.id);
  if (index === -1) return res.status(404).json({ message: 'User not found.' });
  db.users[index].isVerified = isVerified;
  writeDB(db);
  res.json({ message: `User ${isVerified ? 'verified' : 'unverified'}`, user: db.users[index] });
});

app.get('/api/admin/hostels', (req, res) => {
  const db = readDB();
  res.json(db.hostels);
});

app.patch('/api/admin/hostels/:id/status', (req, res) => {
  const { status } = req.body;
  const db = readDB();
  const index = db.hostels.findIndex(h => h.id === req.params.id);
  if (index === -1) return res.status(404).json({ message: 'Hostel not found.' });
  db.hostels[index].status = status;
  if (status === 'Live') db.hostels[index].isVerified = true;
  writeDB(db);
  res.json({ message: `Hostel ${status}`, hostel: db.hostels[index] });
});

// ==========================================
// 9. PASSWORD RESET
// ==========================================
app.post('/api/auth/reset-password', (req, res) => {
  const { email, phone, password } = req.body;
  if (!email || !phone || !password) {
    return res.status(400).json({ message: 'Email, phone and new password are required.' });
  }

  const db = readDB();
  const digits = (value) => String(value || '').replace(/\D/g, '');
  const user = db.users.find(
    (u) =>
      u.role !== 'admin' &&
      u.email.toLowerCase() === email.toLowerCase() &&
      digits(u.phone) === digits(phone)
  );
  if (!user) {
    return res.status(404).json({ message: 'No account matches that email and phone.' });
  }

  user.password = password;
  writeDB(db);
  res.json({ message: 'Password changed. You can log in now.' });
});

// ==========================================
// 10. ROOMMATE (SEEKER TO SEEKER) CHAT
// ==========================================
app.post('/api/chats/direct', (req, res) => {
  const { userId, otherUserId } = req.body;
  const db = readDB();
  const me = db.users.find((u) => u.id === userId);
  const other = db.users.find((u) => u.id === otherUserId);
  if (!me || !other || me.id === other.id) {
    return res.status(404).json({ message: 'This person cannot be messaged.' });
  }

  const existing = db.chats.find(
    (c) =>
      c.hostelName === 'Roommate match' &&
      [c.seekerId, c.ownerId].includes(userId) &&
      [c.seekerId, c.ownerId].includes(otherUserId)
  );
  if (existing) return res.json(existing);

  const chat = {
    id: generateId('c'),
    seekerId: me.id,
    seekerName: me.name,
    ownerId: other.id,
    ownerName: other.name,
    hostelName: 'Roommate match',
    lastMessage: '',
    time: 'Just now',
    unreadCount: 0,
    messages: [],
  };
  db.chats.unshift(chat);
  writeDB(db);
  res.status(201).json(chat);
});

// ==========================================
// 11. NOTIFICATIONS (built from requests and chats)
// ==========================================
function buildNotifications(db, userId) {
  const list = [];

  db.requests
    .filter((r) => r.seekerId === userId)
    .forEach((r) => {
      const titles = {
        Pending: ['Request sent', `Waiting for ${r.hostelName} to reply.`, 'request'],
        Accepted: ['Request accepted', `${r.hostelName} accepted. Pick a visit time.`, 'request'],
        'Visit requested': ['Visit time sent', `Waiting for ${r.hostelName} to confirm ${r.visitSlot}.`, 'visit'],
        'Visit scheduled': ['Visit confirmed', `${r.hostelName}: ${r.visitSlot || 'time to be decided'}.`, 'visit'],
        Visited: ['Visit done', `Waiting for ${r.hostelName} to confirm your booking.`, 'visit'],
        Booked: ['Booking confirmed', `Your bed at ${r.hostelName} is booked.`, 'request'],
        Rejected: ['Request declined', `${r.hostelName} could not accept your request.`, 'request'],
      };
      if (!titles[r.status]) return;
      const [title, subtitle, type] = titles[r.status];
      list.push({ id: `${r.id}-${r.status}`, title, subtitle, type, time: r.moveInDate });
    });

  db.chats
    .filter((c) => c.seekerId === userId || c.ownerId === userId)
    .forEach((c) => {
      const last = c.messages[c.messages.length - 1];
      if (!last || !last.senderId || last.senderId === userId) return;
      const from = c.ownerId === userId ? c.seekerName : c.ownerName;
      list.push({
        id: last.id,
        title: 'New message',
        subtitle: `${from}: ${last.text}`,
        type: 'message',
        time: c.time,
      });
    });

  const user = db.users.find((u) => u.id === userId);
  const read = (user && user.readNotifications) || [];
  return list.map((n) => ({ ...n, isRead: read.includes(n.id) }));
}

app.get('/api/notifications/:userId', (req, res) => {
  res.json(buildNotifications(readDB(), req.params.userId));
});

app.post('/api/notifications/:userId/read', (req, res) => {
  const db = readDB();
  const user = db.users.find((u) => u.id === req.params.userId);
  if (!user) return res.status(404).json({ message: 'User not found.' });
  user.readNotifications = [...new Set([...(user.readNotifications || []), ...(req.body.ids || [])])];
  writeDB(db);
  res.json({ message: 'Marked as read.' });
});

// ==========================================
// 12. LISTING REPORTS
// ==========================================
app.post('/api/reports', (req, res) => {
  const { hostelName, userId, reason, details } = req.body;
  if (!hostelName || !reason) {
    return res.status(400).json({ message: 'hostelName and reason are required.' });
  }
  const db = readDB();
  const user = db.users.find((u) => u.id === userId);
  const report = {
    id: generateId('rep'),
    hostelName,
    reporterName: user ? user.name : 'Seeker',
    reason,
    details: details || '',
    status: 'Open',
  };
  db.reports = [report, ...(db.reports || [])];
  writeDB(db);
  res.status(201).json(report);
});

app.get('/api/admin/reports', (req, res) => {
  res.json(readDB().reports || []);
});

app.patch('/api/admin/reports/:id', (req, res) => {
  const db = readDB();
  const report = (db.reports || []).find((r) => r.id === req.params.id);
  if (!report) return res.status(404).json({ message: 'Report not found.' });
  report.status = 'Resolved';
  writeDB(db);
  res.json(report);
});

// Start server
app.listen(PORT, () => {
  console.log(`Dormly backend running at http://localhost:${PORT}`);
});
