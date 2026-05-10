using System;
using System.Data;
using System.Windows.Forms;
using MySqlConnector;
using translogisys;

namespace TransLogiSys
{
    public partial class Form1 : Form
    {
        public Form1()
        {
            InitializeComponent();
            LoadOrderDetails();
            ApplyRolePermissions(); // 4.3.3 Управление доступом по роли
        }

        // 4.3.3 Управление доступом по роли
        private void ApplyRolePermissions()
        {
            // Если роль не admin — скрыть кнопки удаления и назначения рейса
            //if (AppSession.CurrentUserRole != "admin")
            {
                btnDeleteOrder.Visible = false;
                // btnAssignTrip.Visible = false; // если есть такая кнопка
            }
        }

        // 4.2.2 READ - загрузка данных из VIEW
        private void LoadOrderDetails()
        {
            try
            {
                using (MySqlConnection conn = DBConnection.GetConnection())
                {
                    conn.Open();
                    const string sql = "SELECT * FROM v_order_details ORDER BY created_at DESC";
                    using (MySqlDataAdapter adapter = new MySqlDataAdapter(sql, conn))
                    {
                        DataTable table = new DataTable();
                        adapter.Fill(table);
                        dataGridViewOrders.DataSource = table;
                    }
                }
            }
            catch (MySqlException ex)
            {
                MessageBox.Show($"Ошибка загрузки: {ex.Message}", "Ошибка БД");
            }
        }

        // 4.2.4 UPDATE - изменение статуса через хранимую процедуру
        private void btnUpdateStatus_Click(object sender, EventArgs e)
        {
            if (dataGridViewOrders.SelectedRows.Count == 0)
            {
                MessageBox.Show("Выберите заказ.", "Внимание");
                return;
            }

            int orderId = (int)dataGridViewOrders.SelectedRows[0].Cells["order_id"].Value;

            string newStatus = Microsoft.VisualBasic.Interaction.InputBox(
                "Введите ID нового статуса (1-новый, 2-в пути, 3-доставлен, 4-отменён):",
                "Изменение статуса",
                "2");

            if (!int.TryParse(newStatus, out int newStatusId)) return;

            try
            {
                using (MySqlConnection conn = DBConnection.GetConnection())
                {
                    conn.Open();
                    using (MySqlCommand cmd = new MySqlCommand("sp_change_order_status", conn))
                    {
                        cmd.CommandType = CommandType.StoredProcedure;
                        cmd.Parameters.AddWithValue("p_order_id", orderId);
                        cmd.Parameters.AddWithValue("p_new_status_id", newStatusId);
                        cmd.ExecuteNonQuery();
                    }
                }
                MessageBox.Show("Статус изменён!", "Успех");
                LoadOrderDetails();
            }
            catch (MySqlException ex)
            {
                MessageBox.Show($"Ошибка: {ex.Message}", "Ошибка БД");
            }
        }

        // 4.2.5 DELETE - удаление записи с подтверждением
        private void btnDeleteOrder_Click(object sender, EventArgs e)
        {
            if (dataGridViewOrders.SelectedRows.Count == 0)
            {
                MessageBox.Show("Выберите заказ для удаления.", "Внимание");
                return;
            }

            int orderId = (int)dataGridViewOrders.SelectedRows[0].Cells["order_id"].Value;
            string description = dataGridViewOrders.SelectedRows[0].Cells["description"].Value.ToString();

            // ДИАЛОГ ПОДТВЕРЖДЕНИЯ
            DialogResult result = MessageBox.Show(
                $"Удалить заказ №{orderId} «{description}»?\n\nДействие необратимо.",
                "Подтверждение удаления",
                MessageBoxButtons.YesNo,
                MessageBoxIcon.Warning);

            if (result == DialogResult.Yes)
            {
                try
                {
                    using (MySqlConnection conn = DBConnection.GetConnection())
                    {
                        conn.Open();
                        string sql = "DELETE FROM orders WHERE order_id = @orderId";
                        using (MySqlCommand cmd = new MySqlCommand(sql, conn))
                        {
                            cmd.Parameters.AddWithValue("@orderId", orderId);
                            int rows = cmd.ExecuteNonQuery();

                            if (rows > 0)
                                MessageBox.Show("Заказ удалён!", "Успех");
                            else
                                MessageBox.Show("Заказ не найден.", "Ошибка");
                        }
                    }
                    LoadOrderDetails();
                }
                catch (MySqlException ex)
                {
                    MessageBox.Show($"Ошибка при удалении: {ex.Message}", "Ошибка БД");
                }
            }
        }

        // Кнопка "Загрузить" (READ)
        private void btnLoadData_Click(object sender, EventArgs e)
        {
            LoadOrderDetails();
        }

        // Кнопка "Пользователи" (для Рис. 30)
        private void btnUsers_Click(object sender, EventArgs e)
        {
            UsersForm usersForm = new UsersForm();
            usersForm.ShowDialog();
        }

        private void btnClients_Click(object sender, EventArgs e)
        {
            // Форма справочника клиентов (опционально)
        }

        private void button1_Click(object sender, EventArgs e)
        {
            // Заглушка
        }
    }
}