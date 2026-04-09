minutes = int(input("Enter number of minutes: "))

hours = minutes // 60
remaining_minutes = minutes % 60

if hours == 1:
    hour_text = "1 hr"
else:
    hour_text = str(hours) + " hrs"

if remaining_minutes == 1:
    minute_text = "1 minute"
else:
    minute_text = str(remaining_minutes) + " minutes"

print(hour_text + " " + minute_text)
