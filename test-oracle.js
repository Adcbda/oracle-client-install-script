const oracledb = require('oracledb');

async function main() {
  // Linux 下不要传 libDir；Oracle Client 必须已通过 ldconfig 或 LD_LIBRARY_PATH 可见
  oracledb.initOracleClient();

  console.log('node-oracledb version:', oracledb.versionString);
  console.log('is thin mode:', oracledb.thin);
  console.log('Oracle Client version:', oracledb.oracleClientVersionString);

  const connection = await oracledb.getConnection({
    user: 'system',
    password: 'oracle',

    // Easy Connect 写法：
    // host:port/service_name
    connectString: 'localhost:1521/XE'

    // 如果你的 11g 用 SID，而不是 service_name，可以用完整 DESCRIPTION：
    // connectString: '(DESCRIPTION=(ADDRESS=(PROTOCOL=TCP)(HOST=数据库IP)(PORT=1521))(CONNECT_DATA=(SID=ORCL)))'
  });

  const result = await connection.execute(`
    SELECT
      USER AS CURRENT_USER,
      BANNER
    FROM v$version
    WHERE ROWNUM = 1
  `);

  console.log(result.rows);

  await connection.close();
}

main().catch(err => {
  console.error(err);
  process.exit(1);
});