<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Quotes extends Model
{
    protected $table = 'quotes';
    protected $primaryKey = 'id';
    public $timestamps = false;

    protected $fillable = [
        'quote',
        'author',
        'content',
    ];
}
