package com.grade.dao;

import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Repository;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.Map;
import java.util.function.IntSupplier;

@Repository
public class AccountArchiveDao {
    private final JdbcTemplate jdbc;

    public AccountArchiveDao(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    // 事务确保触发器和业务写入使用同一连接。连接归还池前清除操作人。
    @Transactional
    public int withActor(String role, int id, IntSupplier change) {
        jdbc.update("SET @gg_actor_role = ?, @gg_actor_id = ?", role, id);
        try {
            return change.getAsInt();
        } finally {
            jdbc.execute("SET @gg_actor_role = NULL, @gg_actor_id = NULL");
        }
    }

    public List<Map<String, Object>> findBefore(long before, int limit) {
        return jdbc.queryForList(
                "SELECT event_id, recorded_at, account_role, account_id, masked_login, "
                + "event_type, actor_role, actor_id FROM account_archive "
                + "WHERE recorded_at >= CURRENT_TIMESTAMP(3) - INTERVAL 30 DAY "
                + "AND event_id < ? ORDER BY event_id DESC LIMIT ?", before, limit);
    }

    @Scheduled(fixedDelay = 3600000)
    public void purgeExpiredEvents() {
        jdbc.update("DELETE FROM account_archive WHERE recorded_at < CURRENT_TIMESTAMP(3) - INTERVAL 30 DAY");
    }
}
