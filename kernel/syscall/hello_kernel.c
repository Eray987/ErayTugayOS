#include <linux/kernel.h>
#include <linux/syscalls.h>
#include <linux/uaccess.h>

SYSCALL_DEFINE2(hello_kernel, char __user *, buffer, size_t, length)
{
    const char message[] = "Hello from kernel";

    if (!buffer)
        return -EINVAL;

    if (length < sizeof(message))
        return -EINVAL;

    if (copy_to_user(buffer, message, sizeof(message)))
        return -EFAULT;

    printk(KERN_INFO "hello_kernel syscall was called\n");

    return 0;
}
