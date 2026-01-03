#ifndef LOGGER_H
#define LOGGER_H

#include <stdint.h>

#include "logger_default_config.h"


#define CONCAT_IMPL(a, b) a##b
#define CONCAT(a, b) CONCAT_IMPL(a, b)
#define UNIQUE_VAR(prefix) CONCAT(prefix, __LINE__)

#ifdef __COUNTER__
#define UNIQUE_NAME(prefix) CONCAT(prefix, __COUNTER__)
#else
#define UNIQUE_NAME(prefix) CONCAT(prefix, __LINE__)
#endif

#define LOG_VAR UNIQUE_NAME(log_var)

#define LOGGER_SECTION_ATTR(section_name) __attribute__((used, section(section_name)))


#define LOG_MSG_IMPL(msg, var_name) \
    do { \
        static volatile char var_name[] LOGGER_SECTION_ATTR(".logger_msg") = msg; \
        Log_Msg_Impl((uint32_t)(var_name - start_logger_msg_section)); \
    } while (0)

#define LOG_MSG(level, msg) \
    do { \
        if (level >= LOG_LEVEL) { \
            LOG_MSG_IMPL(msg, CONCAT(LOG_VAR,_msg)); \
        } \
    } while (0)

void Log_Msg_Impl(uint32_t msg_id);
extern char start_logger_msg_section[];

#endif // LOGGER_H