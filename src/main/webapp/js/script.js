// ============================================================================
// Mysuru Tourism Hub - Frontend Interactive Validation & Dynamic Controls
// ============================================================================

document.addEventListener('DOMContentLoaded', function () {
    setupMobileNavigation();
    setupSearchFilter();
    setupBookingForm();
    setupPasswordToggle();
    setupAdminFilters();
});

/**
 * Toggles mobile navigation drawer on small screens.
 */
function setupMobileNavigation() {
    const toggleBtn = document.getElementById('navToggle');
    const navLinks = document.getElementById('navLinks');
    if (!toggleBtn || !navLinks) {
        return;
    }
    toggleBtn.addEventListener('click', function () {
        navLinks.classList.toggle('open');
    });
}

/**
 * Filters cards on places.jsp, homestays.jsp, and guides.jsp by search keyword.
 */
function setupSearchFilter() {
    const searchInput = document.getElementById('cardSearchInput');
    if (!searchInput) {
        return;
    }

    const cards = document.querySelectorAll('[data-search]');
    const emptyState = document.getElementById('emptySearchMessage');

    searchInput.addEventListener('input', function () {
        const query = searchInput.value.trim().toLowerCase();
        let visibleCount = 0;

        cards.forEach(function (card) {
            const haystack = (card.getAttribute('data-search') || '').toLowerCase();
            const isMatch = haystack.indexOf(query) !== -1;
            card.style.display = isMatch ? '' : 'none';
            if (isMatch) {
                visibleCount++;
            }
        });

        if (emptyState) {
            emptyState.style.display = visibleCount === 0 ? 'block' : 'none';
        }
    });
}

/**
 * Handles dynamic Service Selection dropdown & client-side validation on booking.jsp.
 */
function setupBookingForm() {
    const bookingForm = document.getElementById('bookingForm');
    if (!bookingForm) {
        return;
    }

    const serviceTypeSelect = document.getElementById('service_type');
    const serviceIdSelect = document.getElementById('service_id');
    const visitDateInput = document.getElementById('visit_date');

    // Prevent picking past dates in the date picker
    if (visitDateInput) {
        const today = new Date();
        const yyyy = today.getFullYear();
        const mm = String(today.getMonth() + 1).padStart(2, '0');
        const dd = String(today.getDate()).padStart(2, '0');
        visitDateInput.setAttribute('min', yyyy + '-' + mm + '-' + dd);
    }

    // Populate Service Selection dropdown based on selected Service Type
    function updateServiceOptions(preserveSelectedId) {
        if (!serviceTypeSelect || !serviceIdSelect || typeof BOOKING_SERVICES === 'undefined') {
            return;
        }
        const selectedType = serviceTypeSelect.value;
        const items = BOOKING_SERVICES[selectedType] || [];
        const targetId = preserveSelectedId || serviceIdSelect.getAttribute('data-selected') || '';

        serviceIdSelect.innerHTML = '';

        const defaultOption = document.createElement('option');
        defaultOption.value = '';
        defaultOption.textContent = selectedType
            ? '-- Select a ' + selectedType + ' --'
            : '-- Choose Service Type First --';
        serviceIdSelect.appendChild(defaultOption);

        items.forEach(function (item) {
            const option = document.createElement('option');
            option.value = String(item.id);
            option.textContent = item.label;
            if (String(item.id) === String(targetId)) {
                option.selected = true;
            }
            serviceIdSelect.appendChild(option);
        });
    }

    if (serviceTypeSelect) {
        updateServiceOptions(serviceIdSelect ? serviceIdSelect.getAttribute('data-selected') : '');
        serviceTypeSelect.addEventListener('change', function () {
            if (serviceIdSelect) {
                serviceIdSelect.setAttribute('data-selected', '');
            }
            updateServiceOptions('');
        });
    }

    // Client-side form validation before submitting to BookingServlet
    bookingForm.addEventListener('submit', function (event) {
        clearFormErrors();
        let isValid = true;

        const name = document.getElementById('customer_name').value.trim();
        const email = document.getElementById('email').value.trim();
        const phone = document.getElementById('phone').value.trim();
        const serviceType = serviceTypeSelect.value;
        const serviceId = serviceIdSelect.value;
        const visitDate = visitDateInput.value;
        const persons = parseInt(document.getElementById('persons').value, 10);

        if (name.length < 2) {
            setFieldError('customer_name', 'Please enter your full name (minimum 2 characters).');
            isValid = false;
        }

        const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
        if (!emailRegex.test(email)) {
            setFieldError('email', 'Please enter a valid email address.');
            isValid = false;
        }

        const cleanPhone = phone.replace(/[\s\-()+]/g, '');
        if (!/^\d{10,15}$/.test(cleanPhone)) {
            setFieldError('phone', 'Please enter a valid 10 to 15 digit phone number.');
            isValid = false;
        }

        if (serviceType !== 'Homestay' && serviceType !== 'Tour Guide') {
            setFieldError('service_type', 'Please choose Homestay or Tour Guide.');
            isValid = false;
        }

        if (!serviceId) {
            setFieldError('service_id', 'Please select a specific homestay or guide.');
            isValid = false;
        }

        if (!visitDate) {
            setFieldError('visit_date', 'Please select a visit date.');
            isValid = false;
        } else {
            const minDate = visitDateInput.getAttribute('min');
            if (minDate && visitDate < minDate) {
                setFieldError('visit_date', 'Visit date cannot be in the past.');
                isValid = false;
            }
        }

        if (isNaN(persons) || persons < 1 || persons > 50) {
            setFieldError('persons', 'Number of persons must be between 1 and 50.');
            isValid = false;
        }

        if (!isValid) {
            event.preventDefault();
        }
    });
}

function setFieldError(fieldId, message) {
    const errorEl = document.getElementById(fieldId + '_error');
    if (errorEl) {
        errorEl.textContent = message;
    }
}

function clearFormErrors() {
    document.querySelectorAll('.field-error').forEach(function (el) {
        el.textContent = '';
    });
}

/**
 * Show/hide password toggle on login.jsp.
 */
function setupPasswordToggle() {
    const toggleBtn = document.getElementById('togglePasswordBtn');
    const passwordInput = document.getElementById('password');
    if (!toggleBtn || !passwordInput) {
        return;
    }
    toggleBtn.addEventListener('click', function () {
        const isPassword = passwordInput.getAttribute('type') === 'password';
        passwordInput.setAttribute('type', isPassword ? 'text' : 'password');
        toggleBtn.textContent = isPassword ? 'Hide' : 'Show';
    });
}

/**
 * Status filter buttons on admin.jsp.
 */
function setupAdminFilters() {
    const filterButtons = document.querySelectorAll('[data-status-filter]');
    const rows = document.querySelectorAll('tr[data-booking-status]');
    if (!filterButtons.length || !rows.length) {
        return;
    }

    filterButtons.forEach(function (btn) {
        btn.addEventListener('click', function () {
            filterButtons.forEach(function (b) {
                b.classList.remove('active');
            });
            btn.classList.add('active');

            const targetStatus = btn.getAttribute('data-status-filter');
            rows.forEach(function (row) {
                const rowStatus = row.getAttribute('data-booking-status');
                row.style.display = (targetStatus === 'All' || rowStatus === targetStatus) ? '' : 'none';
            });
        });
    });
}
