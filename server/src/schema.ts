/**
 * Collection definitions: how each former Firestore collection maps onto its
 * Postgres table. Field names are the ones the app uses (the old Firestore
 * field names); columns are snake_case.
 */

export type FieldType =
  | 'string'
  | 'number'
  | 'int'
  | 'bool'
  | 'timestamp'
  | 'ref'
  | 'ref[]'
  | 'string[]'
  | 'json';

export interface FieldDef {
  column: string;
  type: FieldType;
}

export interface CollectionDef {
  /** Firestore collection id, e.g. 'User' or 'Artist'. */
  name: string;
  table: string;
  /** For sub-collections: the parent collection id (documents live at Parent/{id}/Name/{id}). */
  parent?: string;
  fields: Record<string, FieldDef>;
}

const f = (column: string, type: FieldType): FieldDef => ({ column, type });

export const collections: Record<string, CollectionDef> = {
  User: {
    name: 'User',
    table: 'users',
    fields: {
      email: f('email', 'string'),
      display_name: f('display_name', 'string'),
      photo_url: f('photo_url', 'string'),
      uid: f('uid', 'string'),
      created_time: f('created_time', 'timestamp'),
      phone_number: f('phone_number', 'string'),
      Type: f('type', 'string'),
      ratings: f('ratings', 'json'),
      favourites: f('favourites', 'ref[]'),
      description: f('description', 'string'),
      location: f('location', 'json'),
      visibility: f('visibility', 'bool'),
    },
  },
  Artist: {
    name: 'Artist',
    table: 'artists',
    parent: 'User',
    fields: {
      instruments: f('instruments', 'ref[]'),
      musicStyles: f('music_styles', 'ref[]'),
      posts: f('posts', 'ref[]'),
      repertoire: f('repertoire', 'string[]'),
      stripeAccountID: f('stripe_account_id', 'string'),
      stripeChargesEnable: f('stripe_charges_enable', 'bool'),
    },
  },
  Buyer: {
    name: 'Buyer',
    table: 'buyers',
    parent: 'User',
    fields: {
      advertisements: f('advertisements', 'ref[]'),
    },
  },
  Instruments: {
    name: 'Instruments',
    table: 'instruments',
    fields: {
      name: f('name', 'string'),
      uid: f('uid', 'string'),
    },
  },
  MusicStyles: {
    name: 'MusicStyles',
    table: 'music_styles',
    fields: {
      name: f('name', 'string'),
      uid: f('uid', 'string'),
    },
  },
  Post: {
    name: 'Post',
    table: 'posts',
    fields: {
      mediaContent: f('media_content', 'json'),
      comments: f('comments', 'json'),
      title: f('title', 'string'),
      songName: f('song_name', 'string'),
      instruments: f('instruments', 'ref[]'),
      styles: f('styles', 'ref[]'),
      likes: f('likes', 'ref[]'),
      user: f('user', 'ref'),
      uid: f('uid', 'string'),
      createdAt: f('created_at', 'timestamp'),
      isPremium: f('is_premium', 'bool'),
      premiumDateEnd: f('premium_date_end', 'timestamp'),
    },
  },
  Advertisement: {
    name: 'Advertisement',
    table: 'advertisements',
    fields: {
      title: f('title', 'string'),
      description: f('description', 'string'),
      location: f('location', 'json'),
      dateInitial: f('date_initial', 'timestamp'),
      dateFinal: f('date_final', 'timestamp'),
      price: f('price', 'number'),
      user: f('user', 'ref'),
      uid: f('uid', 'string'),
      isPremium: f('is_premium', 'bool'),
      premiumDateEnd: f('premium_date_end', 'timestamp'),
    },
  },
  chats: {
    name: 'chats',
    table: 'chats',
    fields: {
      last_message: f('last_message', 'string'),
      last_message_time: f('last_message_time', 'timestamp'),
      group_chat_id: f('group_chat_id', 'int'),
      users: f('users', 'ref[]'),
      user_a: f('user_a', 'ref'),
      user_b: f('user_b', 'ref'),
      last_message_sent_by: f('last_message_sent_by', 'ref'),
      last_message_seen_by: f('last_message_seen_by', 'ref[]'),
      activeUsers: f('active_users', 'ref[]'),
    },
  },
  chat_messages: {
    name: 'chat_messages',
    table: 'chat_messages',
    fields: {
      chat: f('chat', 'ref'),
      text: f('text', 'string'),
      timestamp: f('timestamp', 'timestamp'),
      image: f('image', 'string'),
      video: f('video', 'string'),
      user: f('user', 'ref'),
      isNotification: f('is_notification', 'bool'),
      file: f('file', 'string'),
      proposal: f('proposal', 'json'),
    },
  },
};

/** Quotes a SQL identifier (columns like "user" and "timestamp" are reserved). */
export const q = (ident: string) => `"${ident.replace(/"/g, '""')}"`;
