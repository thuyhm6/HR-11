package com.ait.config;

import ch.qos.logback.classic.Level;
import ch.qos.logback.classic.spi.ILoggingEvent;
import ch.qos.logback.core.filter.Filter;
import ch.qos.logback.core.spi.FilterReply;

import java.util.ArrayList;
import java.util.List;

/**
 * Filter cho appender CONSOLE (logback-spring.xml): chỉ cho log có mức >= {@code level} hiện ra console,
 * file log vẫn ghi đầy đủ theo logging.level.*.
 * Ngoại lệ: các logger trong {@code alwaysAllow} (vd. com.ait.Hr11Application - dòng
 * "Started Hr11Application in X seconds") luôn hiện để biết ứng dụng đã khởi động xong.
 * Khác ThresholdFilter có sẵn của logback ở chỗ hỗ trợ danh sách logger ngoại lệ.
 */
public class ConsoleLogFilter extends Filter<ILoggingEvent> {

    private Level level = Level.TRACE;
    private final List<String> alwaysAllow = new ArrayList<>();

    /** Mức tối thiểu hiển thị ra console (TRACE/DEBUG/INFO/WARN/ERROR); giá trị sai -> TRACE (không lọc). */
    public void setLevel(String level) {
        this.level = Level.toLevel(level, Level.TRACE);
    }

    /** Danh sách logger (cách nhau bằng dấu phẩy) luôn được hiện ra console, kể cả logger con. */
    public void setAlwaysAllow(String loggers) {
        alwaysAllow.clear();
        if (loggers == null) {
            return;
        }
        for (String name : loggers.split(",")) {
            String trimmed = name.trim();
            if (!trimmed.isEmpty()) {
                alwaysAllow.add(trimmed);
            }
        }
    }

    @Override
    public FilterReply decide(ILoggingEvent event) {
        if (!isStarted() || event.getLevel().isGreaterOrEqual(level)) {
            return FilterReply.NEUTRAL;
        }
        String loggerName = event.getLoggerName();
        for (String allowed : alwaysAllow) {
            if (loggerName.equals(allowed) || loggerName.startsWith(allowed + ".")) {
                return FilterReply.NEUTRAL;
            }
        }
        return FilterReply.DENY;
    }
}
