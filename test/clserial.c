/* SDK-free serial calls for the Julia loader test. */
#include <string.h>

int clGetManufacturerInfo(unsigned char *name, int *size, int *version)
{
    static const char text[] = "Test Serial";
    if (name == NULL || *size < (int)sizeof(text)) {
        *size = sizeof(text);
        return -10001; /* CL_ERR_BUFFER_TOO_SMALL */
    }
    memcpy(name, text, sizeof(text));
    *version = 5; /* CL_DLL_VERSION_2_1 */
    return 0;
}

int clSerialWrite(void *port, const unsigned char *data, int *size, int timeout)
{
    if (port != NULL || timeout != 42)
        return -10006; /* CL_ERR_INVALID_REFERENCE */
    if (*size == 0 && data == NULL)
        return 0;
    if (*size == 2 && data != NULL && data[0] == 0x41 && data[1] == 0xff)
        return 0;
    return -10011; /* CL_ERR_INVALID_PTR */
}
