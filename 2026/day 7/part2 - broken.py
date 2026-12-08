# import sys
# sys.tracebacklimit = 0

from copy import deepcopy

def insertToDictArray(dict, key, element):
    array = dict.get(key)
    if array == None:
        dict[key] = [element]
    else:
        dict[key].append(element)

with open("input.txt", "r") as file:

    relatedLocations = {}
    known = {}

    for line in file.readlines():
        parts = line.replace("\n", "").split(" ")

        id = parts[0]

        if "between" in parts:
            id2 = parts[3]
            id3 = parts[5]
            cLocation = ("between", id, id2, id3)
            insertToDictArray(relatedLocations, id, cLocation)
            insertToDictArray(relatedLocations, id2, cLocation)
            insertToDictArray(relatedLocations, id3, cLocation)
        elif "from" in parts:
            x,y = parts[2].split(",")
            id2 = parts[4]
            cLocation = ("from", id, id2, int(x), int(y))

            insertToDictArray(relatedLocations, id, cLocation)
            insertToDictArray(relatedLocations, id2, cLocation)
        else: # Absolute coordinates
            x,y = parts[3].split(",")
            known[id] = (int(x), int(y))

    def compute(key, parents):

        print(key)

        # Return the location of the key if we now it
        if not known.get(key) == None:
            print("Already know location")
            return known.get(key)

        for relatedLocation in relatedLocations[key]:
            if relatedLocation in parents:
                continue

            newParents = deepcopy(parents)
            newParents.append(relatedLocation)

            key1 = relatedLocation[1]
            key2 = relatedLocation[2]
            

            if key1 != key:
                key1Location = compute(key1, newParents)

                # If the first related location was able to be calculated add it to known
                # Otherwise try the next related location
                if key1Location == None:
                    continue

                print("Key1:", key1Location)
                known[key1] = key1Location

            if key2 != key:
                key2Location = compute(key2, newParents)

                # If the first related location was able to be calculated add it to known
                # Otherwise try the next related location
                if key2Location == None:
                    continue

                print("Key2:", key2Location)
                known[key2] = key2Location

            # Location from
            if relatedLocation[0] == "from":
                if key1 == key:
                    return (key2Location[0] + relatedLocation[3], key2Location[1] + relatedLocation[4])
                return (key1Location[0] - relatedLocation[3], key1Location[0] - relatedLocation[4])

            # Location between
            key3 = relatedLocation[3]

            if key3 != key:
                key3Location = compute(key3, newParents)

                # If the first related location was able to be calculated add it to known
                # Otherwise try the next related location
                if key3Location == None:
                    continue

                print("Key3:", key3Location)

                known[key3] = key3Location

            if key1 == key:
                # k1 = (k2+k3)/2
                return ((key2Location[0] + key3Location[0]) / 2, (key2Location[1] + key3Location[1]) / 2)
            elif key2 == key:
                # k1 = (k2+k3)/2
                # k1*2 = k2+k3
                # k1*2-k3 = k2
                return ((2*key1Location[0] - key3Location[0]), (2*key1Location[1] - key3Location[1]))
            else:
                # k1 = (k2+k3)/2
                # k1*2 = k2+k3
                # k1*2-k2 = k3
                return ((2*key1Location[0] - key2Location[0]), (2*key1Location[1] - key2Location[1]))

        print("Could not compute", key)
        
        return None

    #resultLocation = None
    #while resultLocation == None:
    resultLocation = compute("X", [])

    print("Result:", str(int(resultLocation[0])) + "," + str(int(resultLocation[1])))