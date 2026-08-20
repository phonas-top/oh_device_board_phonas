/*
 * Minimal Android property shim for the Realtek vendor library on OpenHarmony.
 * The imported code uses properties for optional feature switches and debug
 * breadcrumbs. OpenHarmony does not provide Android's property service here.
 */
#ifndef CUTILS_PROPERTIES_H
#define CUTILS_PROPERTIES_H

#include <string.h>

#ifndef PROPERTY_VALUE_MAX
#define PROPERTY_VALUE_MAX 92
#endif

static inline int property_get(const char *key, char *value, const char *default_value)
{
    (void)key;
    if (value == NULL) {
        return 0;
    }
    if (default_value == NULL) {
        value[0] = '\0';
        return 0;
    }
    (void)strncpy(value, default_value, PROPERTY_VALUE_MAX - 1);
    value[PROPERTY_VALUE_MAX - 1] = '\0';
    return (int)strlen(value);
}

static inline int property_set(const char *key, const char *value)
{
    (void)key;
    (void)value;
    return 0;
}

#endif /* CUTILS_PROPERTIES_H */
