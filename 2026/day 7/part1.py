with open("input.txt", "r") as file:

    locations = {}

    shovel = None

    for line in file.readlines():
        parts = line.replace("\n", "").split(" ")

        id = parts[0]

        cLocation = None

        if "between" in parts:
            cLocation = ("between", parts[3], parts[5])
        elif "from" in parts:
            x,y = parts[2].split(",")
            cLocation = ("from", int(x), int(y), parts[4])
        else: # Absolute coordinates
            x,y = parts[3].split(",")
            cLocation = ("absolute", int(x), int(y))

        if id == "SHOVEL":
            shovel = cLocation
        else:
            locations[id] = cLocation

    def compute(location):
        if location[0] == "between":
            a = compute(locations[location[1]])
            b = compute(locations[location[2]])
            return ((a[0] + b[0]) / 2, (a[1] + b[1]) / 2)
        elif location[0] == "from":
            origin = compute(locations[location[3]])
            return (origin[0] + location[1], origin[1] + location[2])
        else:
            return (location[1], location[2])

    resultLocation = compute(shovel)
    print("Result:", str(int(resultLocation[0])) + "," + str(int(resultLocation[1])))