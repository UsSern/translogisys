using MySqlConnector;
using System;
using System.Windows.Forms;
using TransLogiSys;

namespace translogisys
{
    public partial class RegisterForm : Form
    {
        private string connectionString = "Server=localhost;Database=translogisys;Uid=root;Pwd=;";

        public RegisterForm()
        {
            InitializeComponent();
            LoadRoles();
        }

        private void LoadRoles()
        {
            // Предполагается, что на форме есть ComboBox с именем cmbRole
            // Если имя другое — замените на своё
            cmbRole.Items.Add("client");
            cmbRole.Items.Add("dispatcher");
            cmbRole.Items.Add("admin");
            cmbRole.SelectedIndex = 0;
        }

        private void btnRegister_Click(object sender, EventArgs e)
        {
            string login = txtLogin.Text.Trim();
            string password = txtPassword.Text;
            string fullName = txtFullName.Text.Trim();
            string email = txtEmail.Text.Trim();
            string role = cmbRole.SelectedItem.ToString();

            if (string.IsNullOrWhiteSpace(login) || password.Length < 3)
            {
                MessageBox.Show("Логин не может быть пустым, пароль — не менее 3 символов.", "Ошибка");
                return;
            }

            string salt = PasswordHelper.GenerateSalt();
            string hash = PasswordHelper.HashPassword(password, salt);

            try
            {
                using (MySqlConnection conn = new MySqlConnection(connectionString))
                {
                    conn.Open();
                    string sql = @"INSERT INTO users (login, password_salt, password_hash, full_name, email, role, created_at) 
                                   VALUES (@login, @salt, @hash, @fullname, @email, @role, NOW())";
                    using (MySqlCommand cmd = new MySqlCommand(sql, conn))
                    {
                        cmd.Parameters.AddWithValue("@login", login);
                        cmd.Parameters.AddWithValue("@salt", salt);
                        cmd.Parameters.AddWithValue("@hash", hash);
                        cmd.Parameters.AddWithValue("@fullname", fullName);
                        cmd.Parameters.AddWithValue("@email", email);
                        cmd.Parameters.AddWithValue("@role", role);
                        cmd.ExecuteNonQuery();
                    }
                }
                MessageBox.Show("Пользователь зарегистрирован!", "Успех");
                this.Close();
            }
            catch (MySqlException ex)
            {
                MessageBox.Show($"Ошибка: {ex.Message}", "Ошибка БД");
            }
        }

        private void label1_Click(object sender, EventArgs e) { }
        private void RegisterForm_Load(object sender, EventArgs e) { }
        private void label5_Click(object sender, EventArgs e) { }
    }
}
