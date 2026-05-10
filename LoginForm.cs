using MySqlConnector;
using System;
using System.Windows.Forms;
using TransLogiSys;

namespace translogisys
{
    public partial class LoginForm : Form
    {
        private string connectionString = "Server=localhost;Database=translogisys;Uid=root;Pwd=;";

        public LoginForm()
        {
            InitializeComponent();
        }

        private void btnLogin_Click(object sender, EventArgs e)
        {
            string login = txtLogin.Text.Trim();
            string password = txtPassword.Text;

            if (string.IsNullOrWhiteSpace(login) || string.IsNullOrWhiteSpace(password))
            {
                MessageBox.Show("Введите логин и пароль.", "Ошибка входа");
                return;
            }

            try
            {
                using (MySqlConnection conn = new MySqlConnection(connectionString))
                {
                    conn.Open();
                    string sql = @"SELECT user_id, full_name, password_salt, password_hash, role 
                                   FROM users 
                                   WHERE login = @login AND is_active = 1";
                    using (MySqlCommand cmd = new MySqlCommand(sql, conn))
                    {
                        cmd.Parameters.AddWithValue("@login", login);
                        using (var reader = cmd.ExecuteReader())
                        {
                            if (!reader.Read())
                            {
                                MessageBox.Show("Неверный логин или пароль.", "Ошибка входа");
                                return;
                            }

                            int userId = reader.GetInt32("user_id");
                            string fullName = reader.GetString("full_name");
                            string salt = reader.GetString("password_salt");
                            string storedHash = reader.GetString("password_hash");
                            string role = reader.GetString("role");
                            reader.Close();

                            if (PasswordHelper.VerifyPassword(password, salt, storedHash))
                            {
                                MessageBox.Show($"Добро пожаловать, {fullName}!", "Успех");
                                Form1 mainForm = new Form1();
                                mainForm.Show();
                                this.Hide();
                            }
                            else
                            {
                                MessageBox.Show("Неверный логин или пароль.", "Ошибка входа");
                            }
                        }
                    }
                }
            }
            catch (MySqlException ex)
            {
                MessageBox.Show($"Ошибка: {ex.Message}", "Ошибка БД");
            }
        }
    }
}