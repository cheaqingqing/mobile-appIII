<?php

namespace App\Http\Controllers\API;

use App\Http\Controllers\Controller;
use App\Models\Property;
use App\Models\PropertyImage;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Storage;

class PropertyImageController extends Controller
{
    // Upload images for a property
    public function store(Request $request, Property $property)
    {
        if ($request->user()->role !== 'owner' ||
            $property->owner_id !== $request->user()->id) {
            return response()->json([
                'message' => 'Unauthorized'
            ], 403);
        }

        $request->validate([
            'images' => 'required|array|max:5',
            'images.*' => 'image|mimes:jpg,jpeg,png,webp|max:5120',
        ]);

        $uploadedImages = [];

        foreach ($request->file('images') as $index => $image) {
            $path = $image->store(
                'properties',
                'public'
            );

            $propertyImage = $property->images()->create([
                'image_path' => $path,
                'is_primary' => $property->images()->count() === 0
                    && $index === 0,
            ]);

            $uploadedImages[] = $propertyImage;
        }

        return response()->json([
            'message' => 'Images uploaded successfully',
            'data' => $uploadedImages
        ], 201);
    }

    // Delete 
    public function destroy(
        Request $request,
        Property $property,
        PropertyImage $image
    ) {
        if ($request->user()->role !== 'owner' ||
            $property->owner_id !== $request->user()->id) {
            return response()->json([
                'message' => 'Unauthorized'
            ], 403);
        }

        if ($image->property_id !== $property->id) {
            return response()->json([
                'message' => 'Image does not belong to this property'
            ], 404);
        }

        Storage::disk('public')->delete($image->image_path);
        $image->delete();

        return response()->json([
            'message' => 'Image deleted successfully'
        ]);
    }
}
