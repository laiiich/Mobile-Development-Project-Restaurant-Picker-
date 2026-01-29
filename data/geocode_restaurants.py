import csv
import time
from geopy.geocoders import Nominatim
from geopy.exc import GeocoderTimedOut, GeocoderServiceError

INPUT_FILE = "filtered_restaurants_2.csv"
OUTPUT_FILE = "filtered_restaurants_geocoded.csv"

def geocode_address(geolocator, address, district, retry=3):
    """Geocode an address with retry logic and multiple strategies"""
    strategies = [
        f"{address}, {district}, Hong Kong",  # Full address with district
        f"{district}, Hong Kong",  # Just district as fallback
        f"{address}, Hong Kong",  # Address without district
    ]
    
    for strategy_idx, full_address in enumerate(strategies):
        for attempt in range(retry):
            try:
                location = geolocator.geocode(full_address, timeout=10)
                if location:
                    # Verify it's in Hong Kong (rough bounding box)
                    if 22.1 <= location.latitude <= 22.6 and 113.8 <= location.longitude <= 114.4:
                        return location.latitude, location.longitude
                    elif strategy_idx == 0:  # Try next strategy if coordinates look wrong
                        break
                break
            except (GeocoderTimedOut, GeocoderServiceError) as e:
                if attempt < retry - 1:
                    time.sleep(1)
                    continue
                break
    
    return None, None

def main():
    print("Starting geocoding process...")
    print(f"Reading from: {INPUT_FILE}")
    print(f"Output will be saved to: {OUTPUT_FILE}")
    
    # Initialize geolocator
    geolocator = Nominatim(user_agent="hkust_restaurant_picker_v1")
    
    # Read input file
    with open(INPUT_FILE, 'r', encoding='utf-8') as infile:
        reader = csv.DictReader(infile)
        fieldnames = reader.fieldnames + ['latitude', 'longitude']
        rows = list(reader)
    
    total = len(rows)
    print(f"Total restaurants to geocode: {total}")
    print("-" * 60)
    
    # Process each row
    geocoded_count = 0
    skipped_count = 0
    
    with open(OUTPUT_FILE, 'w', encoding='utf-8', newline='') as outfile:
        writer = csv.DictWriter(outfile, fieldnames=fieldnames)
        writer.writeheader()
        
        for idx, row in enumerate(rows, 1):
            # Check if already geocoded
            if row.get('latitude') and row.get('longitude'):
                skipped_count += 1
                writer.writerow(row)
                continue
            
            address = row.get('address', '').strip()
            district = row.get('district', '').strip()
            if not address:
                print(f"[{idx}/{total}] No address for: {row.get('companyName', 'Unknown')}")
                row['latitude'] = ''
                row['longitude'] = ''
                writer.writerow(row)
                continue
            
            # Geocode
            print(f"[{idx}/{total}] Geocoding: {row.get('companyName', 'Unknown')[:40]}...")
            lat, lon = geocode_address(geolocator, address, district)
            
            if lat and lon:
                row['latitude'] = lat
                row['longitude'] = lon
                geocoded_count += 1
                print(f"  ✓ Success: ({lat:.6f}, {lon:.6f})")
            else:
                row['latitude'] = ''
                row['longitude'] = ''
                print(f"  ✗ Failed to geocode")
            
            writer.writerow(row)
            
            # Rate limiting - Nominatim allows 1 request per second
            time.sleep(1.1)
            
            # Progress update every 100 restaurants
            if idx % 100 == 0:
                print(f"\nProgress: {idx}/{total} ({idx*100//total}%) - Geocoded: {geocoded_count}, Skipped: {skipped_count}\n")
    
    print("-" * 60)
    print(f"Geocoding complete!")
    print(f"Total processed: {total}")
    print(f"Successfully geocoded: {geocoded_count}")
    print(f"Already had coordinates: {skipped_count}")
    print(f"Failed: {total - geocoded_count - skipped_count}")
    print(f"Output saved to: {OUTPUT_FILE}")

if __name__ == "__main__":
    main()
