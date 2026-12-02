#include <stdio.h>
#include <unistd.h>
#include <sys/syscall.h>

#define __NR_hello_kernel 548

int main()
{
    char buffer[100];

    long result = syscall(__NR_hello_kernel, buffer, sizeof(buffer));

    if (result == 0) {
        printf("%s\n", buffer);
    } else {
        perror("syscall failed");
    }

    return 0;
}
