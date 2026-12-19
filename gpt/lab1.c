#include <stdio.h>

int calculate(int a, int b)
{
    int result = a * b;
    return result;
}

int main()
{
    int x = 5;
    int y = 7;

    int answer = calculate(x, y);

    printf("Answer: %d\n", answer);

    return 0;
}
