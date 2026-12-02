#include <linux/module.h>
#include <linux/kernel.h>
#include <linux/init.h>

static int __init raif_module_init(void)
{
    printk(KERN_INFO "raif_module loaded: Hello from ErayTugay kernel module!\n");
    return 0;
}

static void __exit raif_module_exit(void)
{
    printk(KERN_INFO "raif_module unloaded: Goodbye from ErayTugay kernel module!\n");
}

module_init(raif_module_init);
module_exit(raif_module_exit);

MODULE_LICENSE("GPL");
MODULE_AUTHOR("Eray Tugay");
MODULE_DESCRIPTION("A simple custom kernel module for Linux OS Project");
