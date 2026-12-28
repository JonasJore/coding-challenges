def most_frequent(data: list[str]) -> str:
    frequencies = {}
    for i in data:
        if i not in frequencies:
            frequencies[i] = data[i]
            print(frequencies)
    return ""


print("Example:")
print(most_frequent(["a", "b", "c", "a", "b", "a"]))

# These "asserts" are used for self-checking
assert most_frequent(["a", "b", "c", "a", "b", "a"]) == "a"
assert most_frequent(["a", "a", "bi", "bi", "bi"]) == "bi"

print("The mission is done! Click 'Check Solution' to earn rewards!")

