(function () {
  'use strict';

  var STORAGE_KEY = 'conference_users';

  function getUsers() {
    try {
      return JSON.parse(localStorage.getItem(STORAGE_KEY)) || [];
    } catch (error) {
      return [];
    }
  }

  function saveUsers(users) {
    localStorage.setItem(STORAGE_KEY, JSON.stringify(users));
  }

  function setError(form, id, text) {
    var el = form.querySelector('[data-error-for="' + id + '"]');
    if (el) el.textContent = text || '';
  }

  function clearErrors(form) {
    var errors = form.querySelectorAll('[data-error-for]');
    for (var i = 0; i < errors.length; i++) {
      errors[i].textContent = '';
    }
  }

  function showMessage(id, text, type) {
    var el = document.getElementById(id);
    if (!el) return;
    el.textContent = text || '';
    el.className = 'message' + (type ? ' ' + type : '');
  }

  var registerForm = document.getElementById('register-form');

  if (registerForm) {
    registerForm.addEventListener('submit', function (event) {
      event.preventDefault();
      clearErrors(registerForm);
      showMessage('register-message', '');

      var login = document.getElementById('reg_login').value.trim();
      var password = document.getElementById('reg_password').value;
      var fio = document.getElementById('reg_fio').value.trim().replace(/\s+/g, ' ');
      var phone = document.getElementById('reg_phone').value.trim();
      var email = document.getElementById('reg_email').value.trim();
      var users = getUsers();
      var hasErrors = false;

      if (!/^[A-Za-z0-9]{6,}$/.test(login)) {
        setError(registerForm, 'reg_login', 'Логин: латиница и цифры, не менее 6 символов');
        hasErrors = true;
      } else if (users.some(function (user) { return user.login.toLowerCase() === login.toLowerCase(); })) {
        setError(registerForm, 'reg_login', 'Такой логин уже занят');
        hasErrors = true;
      }

      if (password.length < 8) {
        setError(registerForm, 'reg_password', 'Пароль должен быть не менее 8 символов');
        hasErrors = true;
      }

      if (!/^[А-Яа-яЁё\s]+$/.test(fio) || !/[А-Яа-яЁё]/.test(fio)) {
        setError(registerForm, 'reg_fio', 'ФИО: только кириллица и пробелы');
        hasErrors = true;
      }

      if (!/^8\(\d{3}\)\d{3}-\d{2}-\d{2}$/.test(phone)) {
        setError(registerForm, 'reg_phone', 'Телефон в формате 8(XXX)XXX-XX-XX');
        hasErrors = true;
      }

      if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) {
        setError(registerForm, 'reg_email', 'Введите корректный e-mail');
        hasErrors = true;
      }

      if (hasErrors) {
        showMessage('register-message', 'Проверьте правильность заполнения полей', 'error');
        return;
      }

      users.push({
        login: login,
        password: password,
        fio: fio,
        phone: phone,
        email: email
      });
      saveUsers(users);

      alert('Вы успешно зарегистрировались, ' + fio + '!');
      registerForm.reset();
      window.location.href = 'au.html';
    });
  }

  var loginForm = document.getElementById('login-form');

  if (loginForm) {
    loginForm.addEventListener('submit', function (event) {
      event.preventDefault();
      clearErrors(loginForm);
      showMessage('login-message', '');

      var login = document.getElementById('login_login').value.trim();
      var password = document.getElementById('login_password').value;
      var hasErrors = false;

      if (!login) {
        setError(loginForm, 'login_login', 'Введите логин');
        hasErrors = true;
      }
      if (!password) {
        setError(loginForm, 'login_password', 'Введите пароль');
        hasErrors = true;
      }
      if (hasErrors) {
        showMessage('login-message', 'Заполните все поля', 'error');
        return;
      }

      if (login === 'Conf2027' && password === 'Demo77') {
        showMessage('login-message', 'Вы вошли как администратор', 'success');
        alert('Вы вошли как администратор');
        return;
      }

      var user = getUsers().find(function (item) {
        return item.login.toLowerCase() === login.toLowerCase() && item.password === password;
      });

      if (!user) {
        showMessage('login-message', 'Неверный логин или пароль', 'error');
        setError(loginForm, 'login_password', 'Проверьте логин и пароль');
        return;
      }

      showMessage('login-message', 'Вы успешно вошли, ' + user.fio + '!', 'success');
      alert('Вы успешно вошли, ' + user.fio + '!');
    });
  }
})();
