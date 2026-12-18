/* TripMix: frontend подключается к FastAPI и MariaDB. */
(() => {
  'use strict';

  const API = '/api';
  const HOTEL_IMAGES = id => `images/hotels/hotel-${String(id).padStart(2, '0')}.webp`;
  const HOTEL_FALLBACK = 'images/hotels/hotel-placeholder.svg';
  const DEFAULT_START = '2027-05-10';
  const DEFAULT_END = '2027-05-14';

  const $ = (selector, root = document) => root.querySelector(selector);
  const $$ = (selector, root = document) => [...root.querySelectorAll(selector)];

  async function api(path, options = {}) {
    const headers = { ...(options.headers || {}) };
    if (options.body && !headers['Content-Type']) headers['Content-Type'] = 'application/json';
    const response = await fetch(`${API}${path}`, {
      credentials: 'same-origin',
      ...options,
      headers
    });
    if (response.status === 204) return null;
    const data = await response.json().catch(() => ({}));
    if (!response.ok) {
      const error = new Error(data.detail || `Ошибка запроса (${response.status}).`);
      error.status = response.status;
      throw error;
    }
    return data;
  }

  function message(text) {
    window.alert(text);
  }

  function formatMoney(value) {
    return new Intl.NumberFormat('ru-RU', { maximumFractionDigits: 0 })
      .format(Math.max(0, Number(value) || 0)) + ' ₽';
  }

  function formatDate(value) {
    if (!value) return '—';
    const datePart = String(value).slice(0, 10);
    const parts = datePart.split('-');
    return parts.length === 3 ? `${parts[2]}.${parts[1]}.${parts[0]}` : datePart;
  }

  function escapeText(value) {
    return String(value ?? '');
  }

  function element(tag, className, text) {
    const node = document.createElement(tag);
    if (className) node.className = className;
    if (text !== undefined && text !== null) node.textContent = text;
    return node;
  }

  function redirectToLogin() {
    message('Для этого действия нужно войти в аккаунт.');
    window.location.href = 'login.html';
  }

  async function updateHeader() {
    const actions = $('.header-actions');
    if (!actions) return;
    try {
      const result = await api('/auth/me');
      if (!result.authenticated || !result.user) return;
      actions.replaceChildren();
      const greeting = element('span', 'small muted', result.user.full_name);
      greeting.style.fontWeight = '700';
      const logout = element('button', 'button button-outline', 'Выйти');
      logout.type = 'button';
      logout.addEventListener('click', async () => {
        try {
          await api('/auth/logout', { method: 'POST' });
          window.location.href = 'index.html';
        } catch (error) {
          message(error.message);
        }
      });
      actions.append(greeting, logout);
    } catch (error) {
      console.warn('Не удалось определить пользователя:', error.message);
    }
  }

  function initAuthForms() {
    const form = $('.auth-form');
    if (!form) return;
    const repeatPassword = $('#password-repeat', form);
    const isRegister = Boolean(repeatPassword);

    form.addEventListener('submit', async event => {
      event.preventDefault();
      const email = $('#email', form)?.value.trim();
      const password = $('#password', form)?.value || '';
      try {
        if (isRegister) {
          const fullName = $('#name', form)?.value.trim();
          if (password !== repeatPassword.value) {
            message('Пароли не совпадают.');
            repeatPassword.focus();
            return;
          }
          await api('/auth/register', {
            method: 'POST',
            body: JSON.stringify({ full_name: fullName, email, password })
          });
          message('Аккаунт создан. Вы вошли в систему.');
        } else {
          await api('/auth/login', {
            method: 'POST',
            body: JSON.stringify({ email, password })
          });
          message('Вход выполнен.');
        }
        window.location.href = 'my-trip.html';
      } catch (error) {
        message(error.message);
      }
    });
  }

  function initHomePage() {
    const form = $('.hero-form');
    if (!form) return;
    form.addEventListener('submit', async event => {
      event.preventDefault();
      const city = $('#destination', form)?.value || 'Москва';
      const startDate = $('#date-from', form)?.value || DEFAULT_START;
      const endDate = $('#date-to', form)?.value || DEFAULT_END;
      const travellersText = $('#travellers', form)?.value || '2 человека';
      const travellers = Number.parseInt(travellersText, 10) || 2;
      try {
        await api('/trips', {
          method: 'POST',
          body: JSON.stringify({ city, start_date: startDate, end_date: endDate, travellers_count: travellers })
        });
        message(`Поездка в город «${city}» создана и сохранена в базе данных.`);
        window.location.href = 'hotels.html';
      } catch (error) {
        if (error.status === 401) redirectToLogin();
        else message(error.message);
      }
    });
  }

  async function initHotelCatalog() {
    const grid = $('.product-grid');
    if (!grid || !$('.filter-panel')) return;

    const toolbar = $('.toolbar');
    const search = $('input[type="search"]', toolbar);
    const priceInputs = $$('input[type="number"]', $('.filter-panel'));
    const ratingChecks = $$('input[type="checkbox"]', $('.filter-panel'));
    const applyButton = $('.filter-panel .button-primary');
    const resetButton = $('.filter-panel button[type="reset"]');

    async function loadHotels() {
      const params = new URLSearchParams();
      const query = search?.value.trim();
      if (query) params.set('search', query);
      const minPrice = Number(priceInputs[0]?.value || 0);
      const maxPrice = Number(priceInputs[1]?.value || 0);
      if (minPrice > 0) params.set('min_price', String(minPrice));
      if (maxPrice > 0) params.set('max_price', String(maxPrice));
      const minRating = ratingChecks[0]?.checked ? 4.5 : ratingChecks[1]?.checked ? 4.0 : null;
      if (minRating) params.set('min_rating', String(minRating));
      try {
        const hotels = await api(`/hotels?${params.toString()}`);
        renderHotelCards(grid, hotels);
        const count = $('.section-heading .small.muted');
        if (count) count.textContent = `${hotels.length} вариантов найдено`;
      } catch (error) {
        message(error.message);
      }
    }

    toolbar?.addEventListener('submit', event => { event.preventDefault(); loadHotels(); });
    applyButton?.addEventListener('click', loadHotels);
    search?.addEventListener('input', loadHotels);
    resetButton?.addEventListener('click', () => {
      priceInputs.forEach(input => { input.value = ''; });
      ratingChecks.forEach(input => { input.checked = false; });
      if (search) search.value = '';
      loadHotels();
    });
    await loadHotels();
  }

  function renderHotelCards(grid, hotels) {
    grid.replaceChildren();
    if (!hotels.length) {
      grid.append(element('p', 'empty-state', 'По выбранным условиям отели не найдены.'));
      return;
    }
    hotels.forEach(hotel => {
      const card = element('article', 'card');
      const media = element('div', 'media-placeholder hotel-photo has-photo');
      const image = element('img');
      image.src = hotel.image_url || HOTEL_IMAGES(hotel.id);
      image.alt = `${hotel.name}, ${hotel.city}`;
      image.loading = 'lazy';
      image.dataset.fallback = HOTEL_FALLBACK;
      const cityTag = element('span', 'placeholder-tag', hotel.city);
      media.append(image, cityTag);
      const body = element('div', 'card-body');
      body.append(element('h3', '', hotel.name));
      body.append(element('p', 'card-meta', `${hotel.city} · ${hotel.address}`));
      body.append(element('span', 'rating', hotel.rating ? `★ ${Number(hotel.rating).toFixed(1).replace('.', ',')}` : 'Без рейтинга'));
      const bottom = element('div', 'card-bottom');
      const price = element('strong', 'price', `${formatMoney(hotel.price)} `);
      price.append(element('span', 'small muted', '/ ночь'));
      const details = element('a', 'button button-outline', 'Подробнее');
      details.href = `hotel.html?hotel_id=${hotel.id}`;
      bottom.append(price, details);
      body.append(bottom);
      card.append(media, body);
      grid.append(card);
    });
    initImageFallbacks();
  }

  async function initHotelDetail() {
    const image = $('#hotel-detail-photo');
    if (!image) return;
    const hotelId = Number(new URLSearchParams(window.location.search).get('hotel_id') || 1);
    try {
      const hotel = await api(`/hotels/${hotelId}`);
      const heading = $('h1');
      if (heading) heading.textContent = hotel.name;
      const kicker = $('.detail-layout .page-kicker');
      if (kicker) kicker.textContent = `Отель · ${hotel.city}`;
      const meta = $('.detail-layout .card-meta');
      if (meta) meta.textContent = `★ ${Number(hotel.rating || 0).toFixed(1).replace('.', ',')} · ${hotel.address} · ${hotel.city}`;
      const description = $('.detail-copy .lead');
      if (description) description.textContent = hotel.description || 'Информация об отеле.';
      image.src = hotel.image_url || HOTEL_IMAGES(hotel.id);
      image.alt = `${hotel.name}, ${hotel.city}`;
      image.dataset.fallback = HOTEL_FALLBACK;
      const price = $('.booking-price');
      if (price) price.textContent = formatMoney(hotel.price);
      const addButton = $('.booking-panel a.button');
      addButton?.addEventListener('click', async event => {
        event.preventDefault();
        const dates = $$('input[type="date"]', $('.booking-panel'));
        try {
          await api('/trips/current/items', {
            method: 'POST',
            body: JSON.stringify({
              item_type: 'hotel', item_id: hotel.id, quantity: 1,
              check_in: dates[0]?.value || null,
              check_out: dates[1]?.value || null
            })
          });
          message(`«${hotel.name}» добавлен в поездку.`);
          window.location.href = 'my-trip.html';
        } catch (error) {
          if (error.status === 401) redirectToLogin();
          else message(error.message);
        }
      });
    } catch (error) {
      message(error.message);
    }
    initImageFallbacks();
  }

  async function initTicketsCatalog() {
    const grid = $('.product-grid');
    const pageTitle = $('main h1')?.textContent || '';
    if (!grid || !pageTitle.includes('Билеты и развлечения') || $('.filter-panel')) return;

    // Сохраняем фотографии развлечений из текущей HTML-страницы.
    const oldCards = $$('.card', grid);
    const attractionImages = oldCards.slice(10).map(card => $('img', card)?.getAttribute('src') || 'images/illustrations/activity-placeholder.svg');
    let allItems = [];

    const toolbar = $('.toolbar');
    const search = $('input[type="search"]', toolbar);
    const selects = $$('select', toolbar);

    try {
      const [tickets, activities] = await Promise.all([api('/tickets'), api('/activities')]);
      allItems = [
        ...tickets.map(item => ({ ...item, item_type: 'ticket', label: `Билет · ${item.transport_label.toLowerCase()}` })),
        ...activities.map((item, index) => ({
          ...item,
          item_type: 'activity',
          label: item.category,
          existing_image: item.image_url || attractionImages[index]
        }))
      ];
      renderTicketCards(grid, allItems);
    } catch (error) {
      message(`Не удалось загрузить каталог: ${error.message}`);
      return;
    }

    function applyTicketFilters() {
      const query = (search?.value || '').trim().toLocaleLowerCase('ru');
      const category = selects[0]?.selectedOptions[0]?.textContent.trim() || 'Все варианты';
      const city = selects[1]?.selectedOptions[0]?.textContent.trim() || 'Все города';
      const filtered = allItems.filter(item => {
        const matchesText = !query || `${item.name} ${item.city} ${item.meta || item.address}`.toLocaleLowerCase('ru').includes(query);
        const matchesType = category === 'Все варианты' ||
          (category === 'Билеты' && item.item_type === 'ticket') ||
          (category === 'Развлечения' && item.item_type === 'activity');
        const matchesCity = city === 'Все города' || item.city === city;
        return matchesText && matchesType && matchesCity;
      });
      renderTicketCards(grid, filtered);
      const count = $('.section-heading .small.muted');
      if (count) count.textContent = `${filtered.length} вариантов найдено`;
    }

    search?.addEventListener('input', applyTicketFilters);
    selects.forEach(select => select.addEventListener('change', applyTicketFilters));
  }

  function renderTicketCards(grid, items) {
    grid.replaceChildren();
    if (!items.length) {
      grid.append(element('p', 'empty-state', 'Подходящие варианты не найдены.'));
      return;
    }
    items.forEach(item => {
      const card = element('article', 'card');
      const media = element('div', 'media-placeholder small-media has-photo');
      const image = element('img');
      image.src = item.item_type === 'ticket'
        ? 'images/illustrations/tickets-banner.svg'
        : (item.existing_image || 'images/illustrations/activity-placeholder.svg');
      image.alt = item.item_type === 'ticket' ? 'Иллюстрация билета' : item.name;
      image.loading = 'lazy';
      image.dataset.fallback = 'images/illustrations/activity-placeholder.svg';
      media.append(image, element('span', 'placeholder-tag', item.label));
      const body = element('div', 'card-body');
      body.append(element('h3', '', item.name));
      body.append(element('p', 'card-meta', item.item_type === 'ticket' ? item.meta : `${item.city} · ${item.address}`));
      const bottom = element('div', 'card-bottom');
      const priceText = Number(item.price) > 0 ? formatMoney(item.price) : 'Бесплатно';
      bottom.append(element('strong', 'price', priceText));
      const add = element('button', 'button button-outline', 'Добавить в поездку');
      add.type = 'button';
      add.addEventListener('click', async () => {
        try {
          await api('/trips/current/items', {
            method: 'POST',
            body: JSON.stringify({ item_type: item.item_type, item_id: item.id, quantity: 2 })
          });
          message(`«${item.name}» добавлено в поездку.`);
          window.location.href = 'my-trip.html';
        } catch (error) {
          if (error.status === 401) redirectToLogin();
          else message(error.message);
        }
      });
      bottom.append(add);
      body.append(bottom);
      card.append(media, body);
      grid.append(card);
    });
    initImageFallbacks();
  }

  function createTripItemCard(kind, item, onRemove) {
    const card = element('div', 'trip-mini');
    card.append(element('span', '', kind));
    card.append(element('strong', '', item.name));
    let details = '';
    let itemType = '';
    if (kind === 'ОТЕЛЬ') {
      details = `${item.nights} ноч. · ${item.city} · ${formatDate(item.check_in)}–${formatDate(item.check_out)}`;
      itemType = 'hotel';
    } else if (kind === 'БИЛЕТ') {
      details = `${item.passengers} пассажир(ов) · ${item.type}`;
      itemType = 'ticket';
    } else {
      details = `${item.participants} участник(ов) · ${item.city}`;
      itemType = 'activity';
    }
    card.append(element('span', '', details));
    const footer = element('div', 'trip-mini-footer');
    footer.append(element('strong', '', formatMoney(item.total_price)));
    const remove = element('button', 'button button-quiet', 'Убрать');
    remove.type = 'button';
    remove.addEventListener('click', () => onRemove(itemType, item.id));
    footer.append(remove);
    card.append(footer);
    return card;
  }

  function renderTripSummary(trip) {
    const tripCard = $('.trip-card');
    const summary = $('.summary-panel');
    if (!tripCard || !summary) return;

    const tripTop = $('.trip-top', tripCard);
    const title = $('h2', tripTop);
    const dateLine = $('.small.muted', tripTop);
    if (title) title.textContent = trip ? trip.city : 'Поездка пока не создана';
    if (dateLine) dateLine.textContent = trip
      ? `${formatDate(trip.start_date)} — ${formatDate(trip.end_date)} · ${trip.travellers_count} путешественника(ей)`
      : 'Создайте поездку на главной странице.';

    const items = $('.trip-items', tripCard);
    if (items) {
      items.replaceChildren();
      if (trip) {
        trip.hotels.forEach(item => items.append(createTripItemCard('ОТЕЛЬ', item, removeTripItem)));
        trip.tickets.forEach(item => items.append(createTripItemCard('БИЛЕТ', item, removeTripItem)));
        trip.activities.forEach(item => items.append(createTripItemCard('РАЗВЛЕЧЕНИЕ', item, removeTripItem)));
      }
      if (!trip || (!trip.hotels.length && !trip.tickets.length && !trip.activities.length)) {
        items.append(element('p', 'empty-state', 'Пока нет выбранных объектов. Добавьте отель, билет или развлечение из каталога.'));
      }
    }

    $$('.trip-card .route-item').forEach(row => row.remove());
    const routeHeading = $$('h3', tripCard).find(h => h.textContent.includes('Порядок посещения'));
    if (routeHeading && trip?.route_points?.length) {
      let previous = routeHeading;
      trip.route_points.forEach((point, index) => {
        const row = element('div', 'route-item');
        row.append(element('span', 'route-number', String(index + 1)));
        const info = element('div');
        info.append(element('strong', '', point.name));
        info.append(element('div', 'small muted', point.address));
        row.append(info, element('span', 'small muted', point.type === 'hotel' ? 'Отель' : 'Достопримечательность'));
        previous.after(row);
        previous = row;
      });
    }

    const totals = trip?.totals || { hotel_total: 0, ticket_total: 0, activity_total: 0, total: 0 };
    const total = $('.summary-total', summary);
    if (total) total.textContent = formatMoney(totals.total);
    const rows = $$('.summary-row', summary);
    if (rows[0]) $('strong', rows[0]).textContent = formatMoney(totals.hotel_total);
    if (rows[1]) $('strong', rows[1]).textContent = formatMoney(totals.ticket_total);
    if (rows[2]) $('strong', rows[2]).textContent = formatMoney(totals.activity_total);
    const note = $('.form-note', summary);
    if (note) note.textContent = trip
      ? 'Данные поездки загружены из базы данных. Бронирование и оплата не выполняются.'
      : 'Когда вы создадите поездку и добавите услуги, они появятся здесь.';

    const deleteLink = $$('a.button', summary).find(link => link.textContent.includes('Удалить поездку'));
    if (deleteLink) {
      deleteLink.onclick = async event => {
        event.preventDefault();
        if (!window.confirm('Удалить текущую поездку и все выбранные услуги?')) return;
        try {
          await api('/trips/current', { method: 'DELETE' });
          message('Поездка удалена.');
          window.location.reload();
        } catch (error) { message(error.message); }
      };
    }
  }

  async function removeTripItem(type, id) {
    if (!window.confirm('Убрать этот объект из поездки?')) return;
    try {
      await api(`/trips/current/items/${type}/${id}`, { method: 'DELETE' });
      await loadMyTrip();
    } catch (error) { message(error.message); }
  }

  async function loadMyTrip() {
    try {
      const trip = await api('/trips/current');
      renderTripSummary(trip);
      return trip;
    } catch (error) {
      if (error.status === 401) redirectToLogin();
      else message(error.message);
      return null;
    }
  }

  async function initMyTripPage() {
    if (!$('.trip-card')) return;
    await loadMyTrip();
  }

  function distanceKm(points) {
    const pointsWithCoords = points.filter(p => p.latitude !== null && p.longitude !== null);
    if (pointsWithCoords.length < 2) return 0;
    const rad = value => value * Math.PI / 180;
    let total = 0;
    for (let i = 1; i < pointsWithCoords.length; i++) {
      const a = pointsWithCoords[i - 1];
      const b = pointsWithCoords[i];
      const dLat = rad(b.latitude - a.latitude);
      const dLon = rad(b.longitude - a.longitude);
      const value = Math.sin(dLat / 2) ** 2 + Math.cos(rad(a.latitude)) * Math.cos(rad(b.latitude)) * Math.sin(dLon / 2) ** 2;
      total += 6371 * 2 * Math.atan2(Math.sqrt(value), Math.sqrt(1 - value));
    }
    return total;
  }

  async function initRoutePage() {
    const routeList = $('.route-list');
    if (!routeList) return;
    let trip;
    try { trip = await api('/trips/current'); }
    catch (error) {
      if (error.status === 401) redirectToLogin(); else message(error.message);
      return;
    }
    const heading = $('.section-heading', routeList);
    const count = $('p', heading);
    const city = $('.eyebrow', heading);
    if (count) count.textContent = `${trip?.route_points?.length || 0} мест`;
    if (city) city.textContent = trip?.city || 'Город не выбран';

    const oldRows = $$('.route-item', routeList);
    oldRows.forEach(row => row.remove());
    const addLink = $('a[href="tickets.html"]', routeList);
    const summaryRows = $$('.summary-row', routeList);
    const routePoints = trip?.route_points || [];

    function drawPoints() {
      $$('.route-item[data-point-id]', routeList).forEach(row => row.remove());
      let previous = heading;
      routePoints.forEach((point, index) => {
        const row = element('div', 'route-item');
        row.dataset.pointId = String(point.id);
        row.append(element('span', 'route-number', String(index + 1)));
        const info = element('div');
        info.append(element('strong', '', point.name));
        info.append(element('div', 'small muted', point.address));
        row.append(info);
        const controls = element('div', 'route-controls');
        const up = element('button', 'button', '↑');
        up.type = 'button'; up.disabled = index === 0; up.setAttribute('aria-label', 'Переместить вверх');
        up.addEventListener('click', () => movePoint(index, -1));
        const down = element('button', 'button', '↓');
        down.type = 'button'; down.disabled = index === routePoints.length - 1; down.setAttribute('aria-label', 'Переместить вниз');
        down.addEventListener('click', () => movePoint(index, 1));
        controls.append(up, down);
        row.append(controls);
        previous.after(row);
        previous = row;
      });
      if (count) count.textContent = `${routePoints.length} мест`;
      if (summaryRows[0]) $('strong', summaryRows[0]).textContent = `${distanceKm(routePoints).toFixed(1).replace('.', ',')} км`;
      if (summaryRows[1]) $('strong', summaryRows[1]).textContent = 'Не рассчитывается';
    }

    async function movePoint(index, direction) {
      const target = index + direction;
      if (target < 0 || target >= routePoints.length) return;
      [routePoints[index], routePoints[target]] = [routePoints[target], routePoints[index]];
      drawPoints();
      try {
        await api('/trips/current/route', {
          method: 'PUT',
          body: JSON.stringify({ point_ids: routePoints.map(point => point.id) })
        });
      } catch (error) {
        message(error.message);
        window.location.reload();
      }
    }

    drawPoints();

// Создание интерактивной карты
const mapElement = document.getElementById('route-map');

if (mapElement && window.L) {

    // Координаты Москвы для начального отображения
    const defaultCenter = [55.751244, 37.618423];

    const map = L.map('route-map').setView(defaultCenter, 12);

    // Подключение карт OpenStreetMap
    L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
        attribution: '&copy; OpenStreetMap contributors',
        maxZoom: 19
    }).addTo(map);

    const markers = [];

    // Добавление точек маршрута
    routePoints.forEach((point, index) => {

        const latitude = Number(point.latitude);
        const longitude = Number(point.longitude);

        // Пропускаем точки без координат
        if (
            !Number.isFinite(latitude) ||
            !Number.isFinite(longitude) ||
            latitude < -90 ||
            latitude > 90 ||
            longitude < -180 ||
            longitude > 180
        ) {
            return;
        }

        // Маркер в цветах TripMix
        const marker = L.marker([latitude, longitude]).addTo(map);

        marker.bindPopup(`
            <strong>${index + 1}. ${escapeHtml(point.name)}</strong>
            <br>
            ${escapeHtml(point.address || '')}
        `);

        markers.push(marker);
    });

    // Если есть точки с координатами, показываем весь маршрут
    if (markers.length > 0) {

        const group = L.featureGroup(markers);

        map.fitBounds(group.getBounds(), {
            padding: [40, 40],
            maxZoom: 14
        });

    } else {

        // Если координаты пока отсутствуют,
        // показываем карту города поездки
        map.setView(defaultCenter, 12);
    }

    // Соединяем точки маршрута линией
    const coordinates = routePoints
        .filter(point =>
            point.latitude !== null &&
            point.longitude !== null &&
            Number.isFinite(Number(point.latitude)) &&
            Number.isFinite(Number(point.longitude))
        )
        .map(point => [
            Number(point.latitude),
            Number(point.longitude)
        ]);

    if (coordinates.length > 1) {

        L.polyline(coordinates, {
            color: '#a999ad',
            weight: 4,
            opacity: 0.9,
            dashArray: '8, 8'
        }).addTo(map);

    }

    // Исправление отображения карты после загрузки страницы
    setTimeout(() => {
        map.invalidateSize();
    }, 300);
}
    const saveButton = $$('a.button', routeList).find(link => link.textContent.includes('Сохранить маршрут'));
    saveButton?.addEventListener('click', async event => {
      event.preventDefault();
      try {
        await api('/trips/current/route', {
          method: 'PUT', body: JSON.stringify({ point_ids: routePoints.map(point => point.id) })
        });
        message('Порядок маршрута сохранён в базе данных.');
      } catch (error) { message(error.message); }
    });
    if (!trip) {
      const title = $('h1');
      if (title) title.insertAdjacentText('afterend', ' Создайте поездку на главной странице, чтобы увидеть маршрут.');
    }
  }

  async function initProfilePage() {
    const form = $('#profile-form');
    if (!form) return;
    const status = $('#profile-save-status');
    try {
      const [profile, trip] = await Promise.all([api('/profile'), api('/trips/current')]);
      const fields = {
        'profile-name': profile.full_name,
        'profile-email': profile.email,
        'profile-phone': profile.phone,
        'profile-city': profile.city,
        'profile-style': profile.travel_style || 'Не выбрано',
        'profile-about': profile.about
      };
      Object.entries(fields).forEach(([id, value]) => { const field = $(`#${id}`); if (field) field.value = value || ''; });
      $('#profile-avatar').textContent = profile.full_name.split(/\s+/).slice(0, 2).map(x => x[0]).join('').toLocaleUpperCase('ru');
      $('#profile-preview-name').textContent = profile.full_name;
      $('#profile-preview-email').textContent = profile.email;
      $('#profile-preview-city').textContent = profile.city || 'Не указан';
      $('#profile-preview-phone').textContent = profile.phone || 'Не указан';

      const itemCount = trip ? trip.hotels.length + trip.tickets.length + trip.activities.length : 0;
      $('#profile-stat-trips').textContent = trip ? '1' : '0';
      $('#profile-stat-items').textContent = String(itemCount);
      $('#profile-stat-total').textContent = formatMoney(trip?.totals?.total || 0);
      $('#profile-trip-title').textContent = trip?.trip_name || 'Пока нет поездок';
      $('#profile-trip-details').textContent = trip
        ? `${formatDate(trip.start_date)} — ${formatDate(trip.end_date)} · ${trip.city}`
        : 'Создайте поездку на главной странице.';
    } catch (error) {
      if (error.status === 401) redirectToLogin(); else message(error.message);
      return;
    }

    form.addEventListener('submit', async event => {
      event.preventDefault();
      if (!form.reportValidity()) return;
      const body = {
        full_name: $('#profile-name').value.trim(),
        email: $('#profile-email').value.trim(),
        phone: $('#profile-phone').value.trim(),
        city: $('#profile-city').value.trim(),
        travel_style: $('#profile-style').value,
        about: $('#profile-about').value.trim()
      };
      try {
        await api('/profile', { method: 'PUT', body: JSON.stringify(body) });
        $('#profile-preview-name').textContent = body.full_name;
        $('#profile-preview-email').textContent = body.email;
        $('#profile-preview-city').textContent = body.city || 'Не указан';
        $('#profile-preview-phone').textContent = body.phone || 'Не указан';
        $('#profile-avatar').textContent = body.full_name.split(/\s+/).slice(0, 2).map(x => x[0]).join('').toLocaleUpperCase('ru');
        if (status) status.textContent = 'Изменения сохранены в базе данных.';
        message('Профиль обновлён.');
      } catch (error) {
        if (status) status.textContent = error.message;
        message(error.message);
      }
    });
  }

  function initImageFallbacks() {
    $$('img[data-fallback]').forEach(image => {
      const applyFallback = () => {
        if (image.dataset.fallbackApplied === 'true') return;
        image.dataset.fallbackApplied = 'true';
        image.src = image.dataset.fallback;
      };
      image.addEventListener('error', applyFallback);
      if (image.complete && image.naturalWidth === 0) applyFallback();
    });
  }

  async function init() {
    updateHeader();
    initAuthForms();
    initHomePage();
    await initHotelCatalog();
    await initHotelDetail();
    await initTicketsCatalog();
    await initMyTripPage();
    await initRoutePage();
    await initProfilePage();
    initImageFallbacks();
  }

  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', init);
  } else {
    init();
  }
})();
