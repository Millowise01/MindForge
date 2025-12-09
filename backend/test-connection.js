import dotenv from 'dotenv';
import pg from 'pg';

dotenv.config();

async function testConnection() {
  console.log('Testing PostgreSQL connection...\n');
  console.log('DATABASE_URL:', process.env.DATABASE_URL?.replace(/:[^:@]+@/, ':****@'));
  
  const pool = new pg.Pool({
    connectionString: process.env.DATABASE_URL,
  });

  try {
    const result = await pool.query('SELECT NOW()');
    console.log('\n✓ Connection successful!');
    console.log('✓ Server time:', result.rows[0].now);
    
    const dbResult = await pool.query('SELECT current_database()');
    console.log('✓ Connected to database:', dbResult.rows[0].current_database);
    
    process.exit(0);
  } catch (error) {
    console.error('\n✗ Connection failed!');
    console.error('Error:', error.message);
    console.error('\nPlease check:');
    console.error('1. PostgreSQL is running');
    console.error('2. Database "mindforge" exists');
    console.error('3. DATABASE_URL in .env is correct');
    console.error('4. Username and password are correct');
    process.exit(1);
  } finally {
    await pool.end();
  }
}

testConnection();
