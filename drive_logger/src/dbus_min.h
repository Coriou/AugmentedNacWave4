/* The few libdbus-1 declarations used here (stable public ABI), so that no ARM headers are needed to build. */
#ifndef DBUS_MIN_H
#define DBUS_MIN_H
#include <stdint.h>

typedef struct DBusConnection DBusConnection;
typedef struct DBusMessage DBusMessage;
typedef uint32_t dbus_bool_t;
typedef struct { const char *name, *message; unsigned int dummy; void *padding; } DBusError;
/* Larger than the real one: only libdbus reads inside. */
typedef struct { void *opaque[24]; } DBusMessageIter;

#define DBUS_BUS_SYSTEM 1
#define DBUS_TYPE_ARRAY ((int)'a')
#define DBUS_TYPE_STRUCT ((int)'r')
#define DBUS_TYPE_INT32 ((int)'i')
#define DBUS_TYPE_BYTE ((int)'y')
#define DBUS_TYPE_STRING ((int)'s')

void dbus_error_init(DBusError *);
void dbus_error_free(DBusError *);
DBusConnection *dbus_bus_get_private(int type, DBusError *);
DBusConnection *dbus_connection_open_private(const char *address, DBusError *);
void dbus_connection_set_exit_on_disconnect(DBusConnection *, dbus_bool_t);
void dbus_connection_close(DBusConnection *);
void dbus_connection_unref(DBusConnection *);
dbus_bool_t dbus_connection_read_write(DBusConnection *, int timeout_ms);
dbus_bool_t dbus_connection_get_is_connected(DBusConnection *);
DBusMessage *dbus_connection_pop_message(DBusConnection *);
DBusMessage *dbus_connection_send_with_reply_and_block(DBusConnection *, DBusMessage *, int timeout_ms, DBusError *);
DBusMessage *dbus_message_new_method_call(const char *dest, const char *path, const char *iface, const char *method);
dbus_bool_t dbus_message_is_signal(DBusMessage *, const char *iface, const char *name);
void dbus_message_unref(DBusMessage *);
void dbus_message_iter_init_append(DBusMessage *, DBusMessageIter *);
dbus_bool_t dbus_message_iter_open_container(DBusMessageIter *, int type, const char *sig, DBusMessageIter *);
dbus_bool_t dbus_message_iter_append_basic(DBusMessageIter *, int type, const void *);
dbus_bool_t dbus_message_iter_close_container(DBusMessageIter *, DBusMessageIter *);
dbus_bool_t dbus_message_iter_init(DBusMessage *, DBusMessageIter *);
int dbus_message_iter_get_arg_type(DBusMessageIter *);
void dbus_message_iter_recurse(DBusMessageIter *, DBusMessageIter *);
dbus_bool_t dbus_message_iter_next(DBusMessageIter *);
void dbus_message_iter_get_basic(DBusMessageIter *, void *);
#endif
