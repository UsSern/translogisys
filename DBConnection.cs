using MySqlConnector;

namespace translogisys
{
    public static class DBConnection
    {
        private static string connectionString = "Server=localhost;Database=translogisys;Uid=root;Pwd=;";

        public static MySqlConnection GetConnection()
        {
            return new MySqlConnection(connectionString);
        }
    }
}