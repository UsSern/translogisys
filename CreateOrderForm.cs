using System;
using System.Data;
using System.Windows.Forms;
using MySqlConnector;
using translogisys;

namespace TransLogiSys
{
    public partial class CreateOrderForm : Form
    {
        public CreateOrderForm()
        {
            InitializeComponent();
            LoadClients();
            LoadStatuses();
        }

        private void LoadClients()
        {
            using (MySqlConnection conn = DBConnection.GetConnection())
            {
                conn.Open();
                string sql = "SELECT client_id, name FROM clients";
                using (MySqlDataAdapter adapter = new MySqlDataAdapter(sql, conn))
                {
                    DataTable dt = new DataTable();
                    adapter.Fill(dt);
                    cmbClient.DataSource = dt;
                    cmbClient.ValueMember = "client_id";
                    cmbClient.DisplayMember = "name";
                }
            }
        }

        private void LoadStatuses()
        {
            using (MySqlConnection conn = DBConnection.GetConnection())
            {
                conn.Open();
                string sql = "SELECT status_id, status_name FROM statuses";
                using (MySqlDataAdapter adapter = new MySqlDataAdapter(sql, conn))
                {
                    DataTable dt = new DataTable();
                    adapter.Fill(dt);
                    cmbStatus.DataSource = dt;
                    cmbStatus.ValueMember = "status_id";
                    cmbStatus.DisplayMember = "status_name";
                }
            }
        }

        private void btnSave_Click(object sender, EventArgs e)
        {
            if (cmbClient.SelectedIndex == -1)
            {
                MessageBox.Show("Выберите клиента.", "Ошибка");
                return;
            }
            if (cmbStatus.SelectedIndex == -1)
            {
                MessageBox.Show("Выберите статус.", "Ошибка");
                return;
            }
            if (string.IsNullOrWhiteSpace(txtDescription.Text))
            {
                MessageBox.Show("Введите описание.", "Ошибка");
                return;
            }

            int clientId = (int)cmbClient.SelectedValue;
            int statusId = (int)cmbStatus.SelectedValue;
            string description = txtDescription.Text.Trim();

            try
            {
                using (MySqlConnection conn = DBConnection.GetConnection())
                {
                    conn.Open();
                    string sql = @"INSERT INTO orders (client_id, status_id, description, created_at) 
                                   VALUES (@clientId, @statusId, @description, NOW())";
                    using (MySqlCommand cmd = new MySqlCommand(sql, conn))
                    {
                        cmd.Parameters.AddWithValue("@clientId", clientId);
                        cmd.Parameters.AddWithValue("@statusId", statusId);
                        cmd.Parameters.AddWithValue("@description", description);
                        cmd.ExecuteNonQuery();
                    }
                }
                MessageBox.Show("Заказ добавлен!", "Успех");
                this.DialogResult = DialogResult.OK;
                this.Close();
            }
            catch (MySqlException ex)
            {
                MessageBox.Show($"Ошибка: {ex.Message}", "Ошибка БД");
            }
        }
    }
}