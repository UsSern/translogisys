using System;
using System.Security.Cryptography;
using System.Text;

namespace TransLogiSys
{
    /// <summary>
    /// Вспомогательный класс для безопасного хэширования паролей.
    /// Алгоритм: SHA-256 с уникальной солью для каждого пользователя.
    /// </summary>
    public static class PasswordHelper
    {
        /// <summary>
        /// Генерирует случайную соль: 16 случайных байт → hex-строка (32 символа).
        /// Соль уникальна для каждого пользователя и хранится в БД открыто.
        /// </summary>
        public static string GenerateSalt()
        {
            byte[] saltBytes = new byte[16];
            using (var rng = RandomNumberGenerator.Create())
            {
                rng.GetBytes(saltBytes);
            }
            return BitConverter.ToString(saltBytes).Replace("-", "").ToLower();
        }

        /// <summary>
        /// Вычисляет SHA-256 хэш от строки (соль + пароль).
        /// Возвращает hex-строку (64 символа).
        /// </summary>
        public static string HashPassword(string password, string salt)
        {
            using (var sha = SHA256.Create())
            {
                byte[] inputBytes = Encoding.UTF8.GetBytes(salt + password);
                byte[] hashBytes = sha.ComputeHash(inputBytes);
                return BitConverter.ToString(hashBytes).Replace("-", "").ToLower();
            }
        }

        /// <summary>
        /// Проверяет введённый пароль: вычисляет хэш от (соль + пароль)
        /// и сравнивает с сохранённым хэшем без учёта регистра.
        /// </summary>
        public static bool VerifyPassword(string inputPassword, string salt, string storedHash)
        {
            string computedHash = HashPassword(inputPassword, salt);
            return computedHash.Equals(storedHash, StringComparison.OrdinalIgnoreCase);
        }
    }
}