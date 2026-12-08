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


extern int raw_modevent(module_t mod, int type, void *arg);

// static int modevent(module_t mod, int type, void *arg) {
//     switch (type) {
//     case MOD_LOAD:
//         init();
//         return (0);
//     case MOD_UNLOAD:
//         return (0);
//     default:
//         return (EOPNOTSUPP);
//     }
// }

static moduledata_t mod = {
    STR(KDEV_MODULE_NAME) , raw_modevent, NULL
};

DECLARE_MODULE(KMOD_IDENT(KDEV_MODULE_NAME), mod, SI_SUB_DRIVERS, SI_ORDER_MIDDLE);
MODULE_VERSION(KDEV_MODULE_NAME, 1);
