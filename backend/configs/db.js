const mysql = require('mysql2/promise');

const dbConfig = {
    host: process.env.DB_HOST || 'localhost',
    user: process.env.DB_USER || 'root',
    password: process.env.DB_PASSWORD || '',
    database: process.env.DB_NAME || 'appphone',
    port: process.env.DB_PORT || 3306,
    waitForConnections: true,
    connectionLimit: 10,
    queueLimit: 0
};

const pool = mysql.createPool(dbConfig);

const checkConnection = async () => {
    try {
        const connection = await pool.getConnection();
        console.log('--------------------------------------------------');
        console.log('✅ Connected to MySQL (XAMPP) successfully!');
        console.log(`📡 Database: ${dbConfig.database}`);
        
        const [rows] = await connection.query(`SHOW TABLES LIKE 'users'`);
        if (rows.length > 0) {
            console.log('✅ Table [users] is ready.');
        } else {
            console.log('❌ WARNING: Table [users] not found. Please run the SQL file.');
        }
        console.log('--------------------------------------------------');
        connection.release();
    } catch (err) {
        console.error('--------------------------------------------------');
        console.error('❌ DATABASE CONNECTION ERROR:', err.message);
        console.log('Hint: Make sure XAMPP is open and MySQL is started.');
        console.log('--------------------------------------------------');
    }
};

module.exports = { pool, checkConnection };
