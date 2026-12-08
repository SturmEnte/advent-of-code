with open("input.txt", "r") as file:
    lines = file.read().split("\n")
    seed = lines[0].split(" ")[1]
    start = int(lines[1].split(" ")[2])
    length = int(lines[2].split(" ")[2])

    print(seed, start, length)

    extended = seed

    i = 1
    while len(extended) < start + length:
        extender = extended[(i-1):(2*i-1)]
        for j in range(len(extender)):
            extended += extender[len(extender)-j-1]
        i += 1
        
    print(extended[start-1:start-1+length])
