#include <sys/param.h>
#include <sys/module.h>
#include <sys/kernel.h>
#include <sys/systm.h>
#include <sys/conf.h>
#include <sys/uio.h>

#ifndef KDEV_MODULE_NAME
#error "KDEV_MODULE_NAME must be defined to compile this file"
#endif

#define _STR(x) #x
#define STR(x) _STR(x)
#define _KMOD_IDENT(name) name
#define KMOD_IDENT(name) _KMOD_IDENT(name)


extern void rust_hello_load(void);
extern void rust_hello_unload(void);

static int modevent(module_t mod, int type, void *arg) {
    switch (type) {
    case MOD_LOAD:
        rust_hello_load();
        return (0);
    case MOD_UNLOAD:
        rust_hello_unload();
        return (0);
    default:
        return (EOPNOTSUPP);
    }
}

static moduledata_t mod = {
    STR(KDEV_MODULE_NAME) , modevent, NULL
};

DECLARE_MODULE(KMOD_IDENT(KDEV_MODULE_NAME), mod, SI_SUB_DRIVERS, SI_ORDER_MIDDLE);
MODULE_VERSION(KDEV_MODULE_NAME, 1);
