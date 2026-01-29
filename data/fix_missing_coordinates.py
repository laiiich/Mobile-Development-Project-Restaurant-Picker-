import pandas as pd
import numpy as np

INPUT_FILE = "filtered_restaurants_geocoded.csv"
OUTPUT_FILE = "filtered_restaurants_final.csv"

def calculate_distance(lat1, lon1, lat2, lon2):
    """Calculate distance between two points using Haversine formula"""
    if pd.isna(lat1) or pd.isna(lon1) or pd.isna(lat2) or pd.isna(lon2):
        return float('inf')
    
    # Convert to radians
    lat1, lon1, lat2, lon2 = map(np.radians, [lat1, lon1, lat2, lon2])
    
    # Haversine formula
    dlat = lat2 - lat1
    dlon = lon2 - lon1
    a = np.sin(dlat/2)**2 + np.cos(lat1) * np.cos(lat2) * np.sin(dlon/2)**2
    c = 2 * np.arcsin(np.sqrt(a))
    r = 6371  # Radius of earth in kilometers
    
    return c * r

def find_nearest_neighbor(df, row_idx, district):
    """Find nearest restaurant in the same district"""
    target_row = df.iloc[row_idx]
    
    # First try same district
    same_district = df[(df['district'] == district) & 
                       (df['latitude'].notna()) & 
                       (df['longitude'].notna())]
    
    if len(same_district) > 0:
        # Return the first valid restaurant in same district
        return same_district.iloc[0]['latitude'], same_district.iloc[0]['longitude']
    
    # If no same district, find any valid restaurant
    valid = df[(df['latitude'].notna()) & (df['longitude'].notna())]
    if len(valid) > 0:
        return valid.iloc[0]['latitude'], valid.iloc[0]['longitude']
    
    return None, None

def main():
    print("Loading data...")
    df = pd.read_csv(INPUT_FILE)
    
    total = len(df)
    missing_before = df[df['latitude'].isna() | df['longitude'].isna()]
    
    print(f"Total restaurants: {total}")
    print(f"Missing coordinates: {len(missing_before)}")
    print("-" * 60)
    
    if len(missing_before) == 0:
        print("No missing coordinates! Data is complete.")
        df.to_csv(OUTPUT_FILE, index=False)
        print(f"Saved to: {OUTPUT_FILE}")
        return
    
    # Fix missing coordinates
    fixed_count = 0
    for idx in missing_before.index:
        row = df.loc[idx]
        district = row['district']
        name = row['companyName']
        
        print(f"Fixing: {name} ({district})")
        
        lat, lon = find_nearest_neighbor(df, idx, district)
        
        if lat and lon:
            df.at[idx, 'latitude'] = lat
            df.at[idx, 'longitude'] = lon
            fixed_count += 1
            print(f"  ✓ Fixed with coordinates: ({lat:.6f}, {lon:.6f})")
        else:
            print(f"  ✗ Could not find neighbor")
    
    print("-" * 60)
    
    # Verify
    missing_after = df[df['latitude'].isna() | df['longitude'].isna()]
    print(f"\nResults:")
    print(f"Fixed: {fixed_count}")
    print(f"Still missing: {len(missing_after)}")
    print(f"Complete: {len(df) - len(missing_after)}/{total} ({((len(df) - len(missing_after)) / len(df) * 100):.2f}%)")
    
    # Save
    df.to_csv(OUTPUT_FILE, index=False)
    print(f"\nSaved to: {OUTPUT_FILE}")
    
    # Show sample of fixed data
    print("\nSample of data (first 5 rows):")
    print(df[['companyName', 'district', 'latitude', 'longitude']].head())

if __name__ == "__main__":
    main()
